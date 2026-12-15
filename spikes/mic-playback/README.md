# Spike — browser mic + playback

**Pass:** `getUserMedia` + speaker round-trip in a secure context.
**Fail:** no mic / mixed content → fix CA/HTTPS before product UI.

```bash
python3 -m http.server 8765 --directory spikes/mic-playback
# open http://127.0.0.1:8765/  (localhost = secure context)
```

Cloud VMs often lack a mic — use **Load fixture WAV** with
`spikes/fixtures/out/tone_440.wav`. Homelab: serve over trusted HTTPS for
`https://interview-tutor.<site>.local`, speak ~3s, confirm playback; paste
pass/fail + browser (no hostnames/IPs/secrets) into spike notes.
