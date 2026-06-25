# FFmpeg Media Parser Containment Lab

This is a small defensive security lab where I investigated how FFmpeg behaves while parsing normal and malformed media files, and then built a basic containment script to reduce the risk of unsafe media processing.

The main goal of this project was not to create or test any exploit. The focus was on understanding media parsing behavior, identifying risky points in an upload pipeline, and applying safer handling practices such as validation, sandboxing, resource limits, and logging.

---

## Why I Built This

Media upload systems often process user-submitted videos automatically. For example, a backend server may use FFmpeg to generate thumbnails, extract metadata, or convert media formats.

This creates a security concern because the server has to parse the uploaded file before it knows whether the file is safe or not. If FFmpeg or one of its decoders has a memory corruption vulnerability, a specially crafted file could potentially crash the parser or abuse the decoding process.

In this lab, I tested how FFmpeg and `ffprobe` behave with:

- a normal generated video file,
- a truncated MP4 file,
- a random noise file with an `.mp4` extension.

Then I created a script that acts like a basic security gateway before allowing FFmpeg to process the file.

---

## Project Objective

The objective of this lab was to build a safer media processing workflow with the following controls:

- file existence check,
- file size limit,
- file hash logging,
- early format validation using `ffprobe`,
- Docker-based isolation,
- disabled container network access,
- read-only input mount,
- CPU and memory limits,
- event logging for accepted and rejected files.

---

## Lab Environment

The testing was done in a Kali Linux environment using:

- FFmpeg
- ffprobe
- Docker
- Bash scripting
- strace
- standard Linux file utilities

A separate lab directory was created to avoid mixing test files with normal system files.

```bash
mkdir ~/ffmpeg_safelab
cd ~/ffmpeg_safelab
mkdir input output logs

## Included Sample Files

This repository includes a few small sample files inside the `input/` directory so the lab can be reproduced easily:

- `safe_baseline.mp4` - a clean FFmpeg-generated test video.
- `truncated_test.mp4` - a deliberately truncated version of the baseline video.
- `random_noise.mp4` - random bytes saved with an `.mp4` extension for malformed input testing.

These files are included only for defensive testing of the validation and containment workflow.