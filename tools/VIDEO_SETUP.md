# External Video Generation Setup

This project now includes a minimal OpenAI Videos API client:

- Script: `/Users/wzj/demo/tools/generate_video.py`
- Output default: `/Users/wzj/demo/artifacts/generated/opening_intro.mp4`

## Prerequisites

1. Export an API key:

```bash
export OPENAI_API_KEY="your_api_key_here"
```

2. Run the generator:

```bash
python3 /Users/wzj/demo/tools/generate_video.py \
  --model sora-2 \
  --seconds 8 \
  --resolution 1280x720 \
  --output /Users/wzj/demo/artifacts/generated/opening_intro.mp4 \
  --prompt "生成一段 8 秒的电影级奇幻卡牌对战游戏开场视频。画面从黑场中缓缓显现，一个神秘的卡牌战场逐渐浮现。左侧涌动冰蓝色奥术能量，右侧燃烧赤红色烈焰能量。两位英雄在战场两端对峙：左边是一位冰霜法师，右边是一位狂暴战将。镜头穿过漂浮的灰尘、火星和魔法粒子，缓慢向战场中央推进。随后中央爆发一道金色强光，显现出巨大的 VS。紧接着出现标题 HEARTHSTONE DEMO，字体具有金属感、奇幻感和发光描边。期间有能量斩光、火花、奥术流光快速划过画面，营造大战即将开始的感觉。电影级，构图干净，高细节，无水印。"
```

## Notes

- The script uses Python standard library only.
- It creates the video job, polls until completion, then downloads the resulting file.
- If the API response shape changes, update `resolve_result_url()` in `/Users/wzj/demo/tools/generate_video.py`.
