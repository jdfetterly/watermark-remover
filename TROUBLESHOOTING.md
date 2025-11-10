# Troubleshooting Guide

## Issue: Process Killed (Exit Code 137)

**Symptom**: Container starts processing but gets killed immediately with exit code 137.

**Cause**: Out of Memory (OOM) - Docker Desktop doesn't have enough memory allocated.

**Solution**:
1. Open Docker Desktop
2. Go to **Settings → Resources**
3. Increase **Memory** to at least **20GB** (you have 48GB total RAM)
4. Increase **CPUs** to **8-10 cores**
5. Click **"Apply & Restart"**
6. Wait for Docker Desktop to restart
7. Try processing again

**Check current allocation**:
```bash
./scripts/check-docker-resources.sh
```

## Issue: LaMA Model Not Found

**Symptom**: Error "Unsupported model: lama. Available models: ['cv2']"

**Solution**: Download the model:
```bash
docker run --rm -v "$(pwd)/models:/root/.cache" --entrypoint /bin/bash watermark-remover:latest -c "iopaint download --model lama"
```

## Issue: Processing Very Slow

**Expected**: CPU processing is slow but should complete.
- 291 frames (~10 seconds): 30-60 minutes
- Longer videos: ~2-4 minutes per second of video

**Tips**:
- Run in background: `./scripts/run.sh input/video.mp4 output/video.mp4 &`
- Monitor progress: `./scripts/monitor.sh`
- Check logs: `docker logs -f <container_id>`

## Issue: No Output File Created

**Check**:
1. Verify input file exists: `ls -lh input/`
2. Check for errors in logs
3. Ensure output directory is writable: `ls -ld output/`
4. Check Docker Desktop has enough disk space

## General Tips

1. **Always check Docker Desktop resources** before processing long videos
2. **Monitor progress** using `./scripts/monitor.sh`
3. **Be patient** - CPU processing takes time but is reliable
4. **Check logs** if something seems wrong: `tail -f test-run.log`

