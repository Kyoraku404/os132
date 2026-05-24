<?xml version="1.0" encoding="UTF-8"?>
<interface>
  <requires lib="Qt" version="5.12"/>
  <constant name="bg">#0a0a0f</constant>
  <constant name="accent">#8b5cf6</constant>
  <constant name="text">#f0f0f5</constant>
  <constant name="glass">rgba(26,26,40,0.75)</constant>

  <rect color="bg">
    <width>parent.width</width>
    <height>parent.height</height>
  </rect>

  <image source="background.png" mode="aspectFill">
    <width>parent.width</width>
    <height>parent.height</height>
    <blur radius="32"/>
  </image>

  <column alignment="Center">
    <width>parent.width</width>
    <height>parent.height</height>

    <text color="accent" font.pointSize="48" font.bold="true">ME.10</text>
    <text color="text" font.pointSize="16">Welcome to ME.10</text>

    <rect color="glass" radius="20">
      <width>400</width>
      <height>280</height>
      <border color="accent" width="1"/>
      <column padding="24" spacing="16">
        <text color="text">Sign in to continue</text>
        <text color="text" font.pointSize="14">User: meuser</text>
      </column>
    </rect>

    <text color="text" font.pointSize="12" opacity="0.6">ME.10 Pro · Created by Mohamed Elbouihi</text>
  </column>
</interface>
