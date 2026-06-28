package com.danimarca17.sigmaboydebug.modules;

import com.danimarca17.sigmaboydebug.SigmaboyDebugAddon;
import meteordevelopment.meteorclient.events.render.Render3DEvent;
import meteordevelopment.meteorclient.renderer.ShapeMode;
import meteordevelopment.meteorclient.settings.BoolSetting;
import meteordevelopment.meteorclient.settings.ColorSetting;
import meteordevelopment.meteorclient.settings.DoubleSetting;
import meteordevelopment.meteorclient.settings.IntSetting;
import meteordevelopment.meteorclient.settings.Setting;
import meteordevelopment.meteorclient.settings.SettingGroup;
import meteordevelopment.meteorclient.systems.modules.Module;
import meteordevelopment.meteorclient.utils.Utils;
import meteordevelopment.meteorclient.utils.render.color.Color;
import meteordevelopment.meteorclient.utils.render.color.SettingColor;
import meteordevelopment.orbit.EventHandler;
import net.minecraft.core.BlockPos;
import net.minecraft.world.level.block.entity.BlockEntity;
import net.minecraft.world.level.block.entity.SpawnerBlockEntity;
import net.minecraft.world.level.block.entity.TrialSpawnerBlockEntity;

public class SpawnerFinder extends Module {
    private final SettingGroup sgGeneral = settings.getDefaultGroup();
    private final SettingGroup sgRender = settings.createGroup("Render");

    private final Setting<Integer> maxDistance = sgGeneral.add(new IntSetting.Builder()
        .name("max-distance")
        .description("Maximum distance to render spawners. Set to 0 for loaded chunks only.")
        .defaultValue(0)
        .min(0)
        .sliderMax(512)
        .build()
    );

    private final Setting<Boolean> trialSpawners = sgGeneral.add(new BoolSetting.Builder()
        .name("trial-spawners")
        .description("Also highlights trial spawners.")
        .defaultValue(true)
        .build()
    );

    private final Setting<Boolean> renderBox = sgRender.add(new BoolSetting.Builder()
        .name("render-box")
        .description("Renders a box around the spawner.")
        .defaultValue(true)
        .build()
    );

    private final Setting<Boolean> renderBeam = sgRender.add(new BoolSetting.Builder()
        .name("render-beam")
        .description("Renders a vertical beam above the spawner.")
        .defaultValue(true)
        .build()
    );

    private final Setting<Double> beamHeight = sgRender.add(new DoubleSetting.Builder()
        .name("beam-height")
        .description("Height of the vertical beam.")
        .visible(renderBeam::get)
        .defaultValue(256.0)
        .range(8.0, 512.0)
        .sliderRange(32.0, 320.0)
        .build()
    );

    private final Setting<Double> beamRadius = sgRender.add(new DoubleSetting.Builder()
        .name("beam-radius")
        .description("Distance between the center and outer beam lines.")
        .visible(renderBeam::get)
        .defaultValue(0.18)
        .range(0.0, 0.5)
        .sliderRange(0.0, 0.5)
        .build()
    );

    private final Setting<Integer> fillOpacity = sgRender.add(new IntSetting.Builder()
        .name("fill-opacity")
        .description("Opacity of the box fill.")
        .visible(renderBox::get)
        .defaultValue(45)
        .range(0, 255)
        .sliderMax(255)
        .build()
    );

    private final Setting<SettingColor> color = sgRender.add(new ColorSetting.Builder()
        .name("color")
        .description("Color of the spawner marker.")
        .defaultValue(new SettingColor(255, 0, 0, 255))
        .build()
    );

    private final Color lineColor = new Color(255, 0, 0, 255);
    private final Color sideColor = new Color(255, 0, 0, 45);
    private int count;

    public SpawnerFinder() {
        super(SigmaboyDebugAddon.CATEGORY, "spawner-finder", "Highlights loaded mob spawners with a red vertical beam.");
    }

    @EventHandler
    private void onRender(Render3DEvent event) {
        count = 0;

        for (BlockEntity blockEntity : Utils.blockEntities()) {
            if (!isSpawner(blockEntity)) continue;
            if (!isInRange(blockEntity.getBlockPos())) continue;

            lineColor.set(color.get());
            sideColor.set(color.get());
            sideColor.a = fillOpacity.get();

            if (renderBox.get()) {
                event.renderer.box(blockEntity.getBlockPos(), sideColor, lineColor, ShapeMode.Both, 0);
            }

            if (renderBeam.get()) {
                renderBeam(event, blockEntity.getBlockPos());
            }

            count++;
        }
    }

    private boolean isSpawner(BlockEntity blockEntity) {
        return blockEntity instanceof SpawnerBlockEntity || trialSpawners.get() && blockEntity instanceof TrialSpawnerBlockEntity;
    }

    private boolean isInRange(BlockPos pos) {
        if (maxDistance.get() <= 0) return true;

        double x = mc.player.getX() - (pos.getX() + 0.5);
        double y = mc.player.getY() - (pos.getY() + 0.5);
        double z = mc.player.getZ() - (pos.getZ() + 0.5);
        return x * x + y * y + z * z <= maxDistance.get() * maxDistance.get();
    }

    private void renderBeam(Render3DEvent event, BlockPos pos) {
        double x = pos.getX() + 0.5;
        double y1 = pos.getY() + 0.5;
        double y2 = Math.min(y1 + beamHeight.get(), mc.level.getHeight());
        double z = pos.getZ() + 0.5;
        double radius = beamRadius.get();

        event.renderer.line(x, y1, z, x, y2, z, lineColor);

        if (radius <= 0.0) return;

        event.renderer.line(x - radius, y1, z - radius, x - radius, y2, z - radius, lineColor);
        event.renderer.line(x - radius, y1, z + radius, x - radius, y2, z + radius, lineColor);
        event.renderer.line(x + radius, y1, z - radius, x + radius, y2, z - radius, lineColor);
        event.renderer.line(x + radius, y1, z + radius, x + radius, y2, z + radius, lineColor);
    }

    @Override
    public String getInfoString() {
        return Integer.toString(count);
    }
}
