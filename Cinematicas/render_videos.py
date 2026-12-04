#!/usr/bin/env python3
"""Render the official manifest as H.264/AAC MP4 with burned subtitles and SRT.

Examples: python Cinematicas/render_videos.py --check
          python Cinematicas/render_videos.py --id C01
          python Cinematicas/render_videos.py --encoder auto

The montage module extends the initial renderer with normalization, subtitle
layout, incremental receipts, hardware encoding and full-HUD tutorial framing.
"""
from montaje import main

if __name__ == '__main__':
    raise SystemExit(main())
