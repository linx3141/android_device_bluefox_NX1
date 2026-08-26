/*
 * SPDX-FileCopyrightText: The LineageOS Project
 * SPDX-License-Identifier: Apache-2.0
 *
 * ABI shim for the stock MTK video telephony stack.
 *
 * libsink-mtk.so was built against Android 15/16 and references
 * AudioTrack's constructor without the trailing codecProvenance parameter.
 * Android 17 added that std::string parameter, so the old mangled symbol no
 * longer exists and /system_ext/bin/vtservice fails to link, which in turn
 * keeps the media.VTS service down and blocks IMS initialization.
 *
 * This library exports the legacy mangled constructor and forwards the call
 * to the current constructor with an empty provenance string. It is preloaded
 * into vtservice via LD_PRELOAD (see init.vtservice.rc).
 */

#include <media/AudioTrack.h>

#include <new>
#include <string>

using android::AudioTrack;
using android::content::AttributionSourceState;
using android::wp;

extern "C" __attribute__((used, visibility("default")))
void AudioTrackC1Legacy(
        AudioTrack* self, audio_stream_type_t streamType, uint32_t sampleRate,
        audio_format_t format, audio_channel_mask_t channelMask, size_t frameCount,
        audio_output_flags_t flags,
        const wp<AudioTrack::IAudioTrackCallback>& callback, int32_t notificationFrames,
        audio_session_t sessionId, AudioTrack::transfer_type transferType,
        const audio_offload_info_t* offloadInfo, const AttributionSourceState& attributionSource,
        const audio_attributes_t* pAttributes, bool doNotReconnect, float maxRequiredSpeed,
        audio_port_handle_t selectedDeviceId)
        __asm__("_ZN7android10AudioTrackC1E19audio_stream_type_tj14audio_format_t20audio_channel_mask_tm20audio_output_flags_tRKNS_2wpINS0_19IAudioTrackCallbackEEEi15audio_session_tNS0_13transfer_typeEPK20audio_offload_info_tRKNS_7content22AttributionSourceStateEPK18audio_attributes_tbfi");

extern "C" __attribute__((used, visibility("default")))
void AudioTrackC1Legacy(
        AudioTrack* self, audio_stream_type_t streamType, uint32_t sampleRate,
        audio_format_t format, audio_channel_mask_t channelMask, size_t frameCount,
        audio_output_flags_t flags,
        const wp<AudioTrack::IAudioTrackCallback>& callback, int32_t notificationFrames,
        audio_session_t sessionId, AudioTrack::transfer_type transferType,
        const audio_offload_info_t* offloadInfo, const AttributionSourceState& attributionSource,
        const audio_attributes_t* pAttributes, bool doNotReconnect, float maxRequiredSpeed,
        audio_port_handle_t selectedDeviceId) {
    new (self) AudioTrack(streamType, sampleRate, format, channelMask, frameCount, flags, callback,
                          notificationFrames, sessionId, transferType, offloadInfo,
                          attributionSource, pAttributes, doNotReconnect, maxRequiredSpeed,
                          selectedDeviceId, std::string());
}
