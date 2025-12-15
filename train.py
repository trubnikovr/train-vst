import argparse
import datetime
import glob
import os
import subprocess
from pathlib import Path


def sh(cmd: list[str]) -> None:
    print("\n$", " ".join(cmd))
    subprocess.check_call(cmd)


def ensure_dir(p: Path) -> None:
    p.mkdir(parents=True, exist_ok=True)


def get_model_dir(base_dir: Path, ignore_previous: bool) -> Path:
    base_str = "ddsp-training"
    existing = sorted(base_dir.glob(f"{base_str}-*"))
    if existing and not ignore_previous:
        return existing[-1]
    now = datetime.datetime.now().strftime("%Y-%m-%d-%H%M")
    return base_dir / f"{base_str}-{now}"


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--name", default="My_Instrument", help="Имя модели/экспорта")
    ap.add_argument("--trains_dir", default="trains", help="Папка с .mp3/.wav")
    ap.add_argument("--work_dir", default="work", help="Рабочая папка")
    ap.add_argument("--steps", type=int, default=30000, help="Training steps")
    ap.add_argument("--ignore_previous", action="store_true", help="Начать новый run")
    args = ap.parse_args()

    trains_dir = Path(args.trains_dir)
    work_dir = Path(args.work_dir)

    audio_dir = work_dir / "audio"
    data_dir = work_dir / "data"
    runs_dir = work_dir / "runs"

    ensure_dir(audio_dir)
    ensure_dir(data_dir)
    ensure_dir(runs_dir)

    # 1) Собираем список файлов
    files = list(trains_dir.glob("*.mp3")) + list(trains_dir.glob("*.wav"))
    if not files:
        raise SystemExit(f"❌ В папке `{trains_dir}` нет .mp3/.wav файлов")

    # 2) Копируем в work/audio (чтобы пути были простые)
    for f in files:
        dst = audio_dir / f.name.replace(" ", "_")
        if not dst.exists():
            dst.write_bytes(f.read_bytes())

    # 3) Готовим TFRecord (если ещё не готов)
    tfrecord = data_dir / "train.tfrecord"
    if not glob.glob(str(tfrecord) + "*"):
        sh([
            "ddsp_prepare_tfrecord",
            f"--input_audio_filepatterns={audio_dir}/*",
            f"--output_tfrecord_path={tfrecord}",
            "--num_shards=10",
            "--sample_rate=16000",
            "--frame_rate=50",
            "--example_secs=4.0",
            "--hop_secs=1.0",
            "--viterbi=False",   # важно для macOS M2 (без hmmlearn)
            "--center=True",
        ])
    else:
        print(f"✅ TFRecord уже существует: {tfrecord}*")

    # 4) Выбираем run-папку
    model_dir = get_model_dir(runs_dir, args.ignore_previous)
    ensure_dir(model_dir)

    file_pattern = str(data_dir / "train.tfrecord*")
    fp_str = f"TFRecordProvider.file_pattern='{file_pattern}'"

    # 5) Train
    sh([
        "ddsp_run",
        "--mode=train",
        f"--save_dir={model_dir}",
        "--gin_file=models/vst/vst.gin",
        "--gin_file=datasets/tfrecord.gin",
        f"--gin_param={fp_str}",
        "--gin_param=TFRecordProvider.centered=True",
        "--gin_param=TFRecordProvider.frame_rate=50",
        "--gin_param=batch_size=16",
        f"--gin_param=train_util.train.num_steps={args.steps}",
        "--gin_param=train_util.train.steps_per_save=300",
        "--gin_param=trainers.Trainer.checkpoints_to_keep=3",
    ])

    print("\n✅ Training finished!")
    print("Run folder:", model_dir)
    print(f"Next: python export.py --run_dir '{model_dir}' --name '{args.name}'")


if __name__ == "__main__":
    # частый фикс для protobuf на macOS
    os.environ.setdefault("PROTOCOL_BUFFERS_PYTHON_IMPLEMENTATION", "python")
    main()
