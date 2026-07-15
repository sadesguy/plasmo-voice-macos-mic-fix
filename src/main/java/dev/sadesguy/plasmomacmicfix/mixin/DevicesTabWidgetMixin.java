package dev.sadesguy.plasmomacmicfix.mixin;

import org.spongepowered.asm.mixin.Final;
import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.Shadow;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;
import su.plo.voice.api.client.audio.device.AudioDevice;
import su.plo.voice.api.client.audio.device.DeviceManager;
import su.plo.voice.api.client.audio.device.DeviceType;
import su.plo.voice.client.gui.settings.tab.DevicesTabWidget;

/**
 * Backports the input-device replacement order from
 * plasmoapp/plasmo-voice@56fbe69 to Plasmo Voice 2.0.9.
 *
 * <p>CoreAudio/Java Sound may refuse a replacement capture line while the old
 * line still owns the microphone. Close the existing input immediately before
 * Plasmo Voice opens its replacement.</p>
 */
@Mixin(value = DevicesTabWidget.class, remap = false)
public abstract class DevicesTabWidgetMixin {

    @Shadow
    @Final
    private DeviceManager devices;

    @Inject(
            method = "reloadInputDevice",
            at = @At(
                    value = "INVOKE",
                    target = "Lsu/plo/voice/api/client/audio/device/DeviceManager;openInputDevice(Ljavax/sound/sampled/AudioFormat;Lsu/plo/voice/api/util/Params;)Lsu/plo/voice/api/client/audio/device/InputDevice;",
                    shift = At.Shift.BEFORE,
                    remap = false
            ),
            require = 1,
            remap = false
    )
    private void plasmoMacMicFix$closeOldInputBeforeReplacement(CallbackInfo callbackInfo) {
        devices.getDevices(DeviceType.INPUT).forEach(AudioDevice::close);
    }
}
