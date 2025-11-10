# Performance Notes for Video Processing

## Configuration Optimized for Standard/Long Videos

The Docker setup has been optimized for processing videos of standard length (291+ frames) and longer videos.

### Resource Allocation

- **Memory**: 16GB (increased from 8GB)
- **CPUs**: 8 cores (increased from 6)
- **Shared Memory**: 4GB (increased from 2GB)

These settings are appropriate for your M4 Pro with 48GB RAM and provide headroom for longer videos.

### Expected Processing Times

**On CPU (current setup):**
- **291 frames (~10 seconds @ 30fps)**: ~30-60 minutes
- **Longer videos**: ~2-4 minutes per second of video

**Note**: Processing is CPU-bound and will be slower than GPU, but should complete successfully with the current configuration.

### Monitoring Progress

Use the monitoring script to check progress:
```bash
./scripts/monitor.sh
```

Or view logs directly:
```bash
docker logs -f <container_id>
```

### Tips for Longer Videos

1. **Run in background**: Use `&` or `nohup` for very long videos
2. **Monitor resources**: Use `./scripts/monitor.sh` to check CPU/memory usage
3. **Be patient**: CPU processing is slow but reliable
4. **Check Docker Desktop**: Ensure Docker Desktop has enough resources allocated (Settings → Resources)

### Future Optimizations

For production use with many videos:
- Consider GPU acceleration (requires cloud deployment)
- Batch processing multiple videos
- Queue system for handling multiple requests

