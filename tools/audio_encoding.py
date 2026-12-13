"""Encode PCM16 (mono or stereo) directly to Ogg Vorbis; requires ffmpeg in PATH."""
import subprocess
from pathlib import Path


def write_ogg(path: Path, pcm: bytes, sample_rate: int = 48000, channels: int = 1, quality: int = 6) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run(
        [
            "ffmpeg", "-hide_banner", "-loglevel", "error", "-y",
            "-f", "s16le", "-ar", str(sample_rate), "-ac", str(channels),
            "-i", "pipe:0", "-c:a", "libvorbis", "-q:a", str(quality),
            str(path),
        ],
        input=pcm,
        check=True,
    )
