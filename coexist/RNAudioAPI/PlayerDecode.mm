#import "PlayerDecode.h"
#include <cmath>
extern "C" {
#include <libavcodec/avcodec.h>
#include <libavformat/avformat.h>
#include <libavutil/channel_layout.h>
#include <libavutil/opt.h>
#include <libavutil/samplefmt.h>
#include <libswresample/swresample.h>
}

// The calls react-native-audio-api makes to decode AAC, in its order.
@implementation PlayerDecode
+ (NSString *)decode:(NSString *)path {
  AVFormatContext *fmt = nullptr;
  if (avformat_open_input(&fmt, path.fileSystemRepresentation, nullptr, nullptr) < 0) return @"FAILED open";
  if (avformat_find_stream_info(fmt, nullptr) < 0) return @"FAILED stream info";
  const int idx = av_find_best_stream(fmt, AVMEDIA_TYPE_AUDIO, -1, -1, nullptr, 0);
  if (idx < 0) return @"FAILED no audio stream";
  AVCodecParameters *par = fmt->streams[idx]->codecpar;
  const AVCodec *codec = avcodec_find_decoder(par->codec_id);
  if (!codec) return @"FAILED no decoder";
  AVCodecContext *ctx = avcodec_alloc_context3(codec);
  avcodec_parameters_to_context(ctx, par);
  if (avcodec_open2(ctx, codec, nullptr) < 0) return @"FAILED codec open";

  SwrContext *swr = swr_alloc();
  AVChannelLayout out;
  av_channel_layout_default(&out, 2);
  av_opt_set_chlayout(swr, "in_chlayout", &ctx->ch_layout, 0);
  av_opt_set_int(swr, "in_sample_rate", ctx->sample_rate, 0);
  av_opt_set_sample_fmt(swr, "in_sample_fmt", ctx->sample_fmt, 0);
  av_opt_set_chlayout(swr, "out_chlayout", &out, 0);
  av_opt_set_int(swr, "out_sample_rate", 48000, 0);
  av_opt_set_sample_fmt(swr, "out_sample_fmt", AV_SAMPLE_FMT_FLT, 0);
  int r = swr_init(swr);
  if (r < 0) return [NSString stringWithFormat:@"FAILED swr_init %d", r];

  uint8_t **buf = nullptr;
  const int cap = 16384;
  if (av_samples_alloc_array_and_samples(&buf, nullptr, 2, cap, AV_SAMPLE_FMT_FLT, 0) < 0) return @"FAILED alloc";
  AVPacket *pkt = av_packet_alloc();
  AVFrame *frame = av_frame_alloc();
  long total = 0;
  double energy = 0;
  // Twice, with a seek back to the start in between.
  for (int pass = 0; pass < 2; pass++) {
    while (av_read_frame(fmt, pkt) >= 0) {
      if (pkt->stream_index == idx && avcodec_send_packet(ctx, pkt) >= 0) {
        while (avcodec_receive_frame(ctx, frame) >= 0) {
          int n = swr_convert(swr, buf, cap, (const uint8_t **)frame->extended_data, frame->nb_samples);
          if (n > 0) {
            total += n;
            const float *f = (const float *)buf[0];
            for (int i = 0; i < n * 2; i++) energy += f[i] * f[i];
          }
          av_frame_unref(frame);
        }
      }
      av_packet_unref(pkt);
    }
    if (pass == 0) {
      avcodec_flush_buffers(ctx);
      if (av_seek_frame(fmt, idx, 0, AVSEEK_FLAG_BACKWARD) < 0) return @"FAILED seek";
    }
  }
  av_packet_free(&pkt);
  av_frame_free(&frame);
  av_freep(&buf[0]);
  av_freep(&buf);
  swr_free(&swr);
  avcodec_free_context(&ctx);
  avformat_close_input(&fmt);
  const double rms = total ? std::sqrt(energy / (total * 2)) : 0;
  if (total < 48000 * 2 || !(rms > 0.001 && rms < 1.0)) return [NSString stringWithFormat:@"FAILED %ld samples rms %f", total, rms];
  return [NSString stringWithFormat:@"ok %ld samples rms %.4f", total, rms];
}
@end
