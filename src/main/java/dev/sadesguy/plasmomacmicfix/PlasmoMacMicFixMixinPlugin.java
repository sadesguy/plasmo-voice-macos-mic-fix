package dev.sadesguy.plasmomacmicfix;

import net.fabricmc.loader.api.FabricLoader;
import net.fabricmc.loader.api.ModContainer;
import org.objectweb.asm.tree.ClassNode;
import org.spongepowered.asm.mixin.extensibility.IMixinConfigPlugin;
import org.spongepowered.asm.mixin.extensibility.IMixinInfo;

import java.util.List;
import java.util.Set;

/** Enables the patch only inside RPM RolePlay with the audited Plasmo version. */
public final class PlasmoMacMicFixMixinPlugin implements IMixinConfigPlugin {

    private boolean enabled;

    @Override
    public void onLoad(String mixinPackage) {
        boolean rpmLauncher = System.getProperty("app.launcher.rpm") != null;
        String plasmoVersion = FabricLoader.getInstance()
                .getModContainer("plasmovoice")
                .map(ModContainer::getMetadata)
                .map(metadata -> metadata.getVersion().getFriendlyString())
                .orElse("");

        enabled = rpmLauncher && plasmoVersion.equals("2.0.9");
        if (rpmLauncher && !enabled) {
            System.err.printf(
                    "[Plasmo macOS mic fix] Disabled: expected Plasmo Voice 2.0.9, found %s%n",
                    plasmoVersion.isEmpty() ? "none" : plasmoVersion
            );
        }
    }

    @Override
    public String getRefMapperConfig() {
        return null;
    }

    @Override
    public boolean shouldApplyMixin(String targetClassName, String mixinClassName) {
        return enabled;
    }

    @Override
    public void acceptTargets(Set<String> myTargets, Set<String> otherTargets) {
    }

    @Override
    public List<String> getMixins() {
        return null;
    }

    @Override
    public void preApply(String targetClassName,
                         ClassNode targetClass,
                         String mixinClassName,
                         IMixinInfo mixinInfo) {
    }

    @Override
    public void postApply(String targetClassName,
                          ClassNode targetClass,
                          String mixinClassName,
                          IMixinInfo mixinInfo) {
    }
}
