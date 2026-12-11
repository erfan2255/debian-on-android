<div align="left">
    <a href="README-FA.md">Persian (فارسی)</a>
</div>

<div align="center">
    <img src="Images/Openlogo-debianV2.svg" alt="Debian Logo" width="100"/>
    <h1>Ultimate OS - Debian 13 on Android - V13.1 Masterclass</h1>
    <h3>Turn your Android device into a lightweight, hardware-accelerated Linux PC &amp; Windows Gaming Powerhouse</h3>
    <p>A simple, one-line command to install a fast, stable, hardware-accelerated Debian environment with AI coding agents and optional Windows emulation on any Android device using Termux.</p>
    <p>
        <img src="https://img.shields.io/github/license/erfan2255/debian-on-android?style=square" alt="License">
        <img src="https://img.shields.io/github/last-commit/erfan2255/debian-on-android?style=square" alt="Last Commit">
        <a href="https://opensource.org"><img src="https://badges.frapsoft.com/os/v1/open-source.svg?v=103" alt="Open Source"></a>
    </p>
</div>

<hr>

<h3>► Purpose</h3>
<p>The goal of this project is to provide a seamless, lightweight, and fully automated way for users to get a powerful desktop OS experience on Android without needing root access. Designed for developers, tablet users (such as Xiaomi Pad 7 / Poco F3), and AI enthusiasts who want native GPU acceleration and rock-solid stability.</p>

<hr>

<h3>► Masterclass Features (V13.1 Updates)</h3>
<ul>
    <li><strong>🚀 VIP Graphical Setup:</strong> Full-screen curses-based TUI installer (<code>dialog</code>) with safe cancel/default handling and idempotent re-run support.</li>
    <li><strong>⚡ Native Adreno GPU Acceleration (Freedreno + Turnip KGSL):</strong> Automatically installs container-patched Mesa Freedreno &amp; Turnip drivers (Adreno 6xx / 7xx / 8xx — including <strong>Xiaomi Pad 7 Adreno 732</strong>) for native OpenGL, OpenGL ES, and Vulkan with zero VirGL socket overhead, plus <code>virglrenderer-android</code> for Mali GPUs and a <code>gpu-zink</code> helper.</li>
    <li><strong>🪶 Lightweight &amp; Stable:</strong> Uses lean <code>--no-install-recommends</code> desktop packages (XFCE4 / LXQt / i3wm), holds custom GPU packages against accidental <code>apt upgrade</code> overwrites, and cleans package caches automatically.</li>
    <li><strong>🤖 Google Antigravity 2.0 &amp; AI Hub:</strong> Auto-detects and installs the latest native Google Antigravity 2.0 release (with persistent Google login via <code>--password-store=basic</code>) + official Antigravity CLI (<code>agy</code>), <code>update-antigravity</code>, <code>sync-antigravity</code>, Cursor IDE, VS Code, Reasonix, and Aider.</li>
    <li><strong>🎛️ Desktop Control Center &amp; 1-Tap Widgets:</strong> Visual Desktop Control Center for GPU diagnostics, toggling Tablet (DPI 144) ↔ Desktop/Monitor (DPI 96) modes, updating Antigravity/GPU drivers, and cleaning caches — plus ready-made <code>~/.shortcuts</code> for 1-tap launch via <strong>Termux:Widget</strong>.</li>
    <li><strong>💾 Smart Backup &amp; Restore Manager:</strong> Run <code>backup-manager</code> in Termux (or <code>backup-home</code> inside Debian) for fast dated user/Antigravity backups or full OS snapshots with safe restore confirmation.</li>
    <li><strong>🔊 Automatic Audio &amp; Clipboard:</strong> <code>start-x11</code> auto-starts PulseAudio (native Android AAudio 48kHz with OpenSL ES fallback) and includes <code>xclip</code> for smooth Android ↔ Linux copy-paste.</li>
    <li><strong>🎮 Optional Windows Emulation:</strong> Pure ARM64/ARMv9-ready Box64 + Wine (WoW64) + Winetricks integration with 1-click GUI helpers for DirectX (DXVK/VKD3D/D8VK), Visual C++ libraries, MS Office, and double-click <code>.exe</code> execution.</li>
    <li><strong>🛒 Debian Software Center:</strong> Install popular Linux apps (LibreOffice, Syncthing for live PC–Tablet sync, GitHub CLI <code>gh</code>, VLC, Telegram, GIMP, Kdenlive, OBS Studio, Blender, Inkscape, Audacity, Geany, Transmission) with a visual checkbox GUI.</li>
    <li><strong>🔋 OS-Power Management System:</strong> Switch cleanly between 🟢 Power Saver (Software), 🟡 Balanced (Native Adreno KGSL Tear-Free / VirGL), 🔴 Performance (Max GPU + Box64 Dynarec), and VirGL Compatibility fallback.</li>
    <li><strong>📱 The Magic Desktop:</strong> Automatically binds <code>/sdcard</code> into your desktop session and links Android <code>Downloads</code>, <code>DCIM</code>, and <code>Documents</code> right onto your Linux desktop.</li>
    <li><strong>👆 Tablet Touch Optimizations:</strong> Dedicated Tablet Mode enabling High DPI (144) scaling and the <code>onboard</code> virtual keyboard across XFCE4, LXQt, and i3wm.</li>
    <li><strong>🌐 Hardware Accelerated Web:</strong> Choose between Firefox ESR, Vulkan-enabled Chromium, both, or neither.</li>
</ul>

<hr>

<h3>► Requirements</h3>
<ul>
    <li>An Android device (phone or tablet) — Snapdragon (Adreno 6xx/7xx/8xx) recommended for native Freedreno/Turnip 3D acceleration; Mali/Exynos/MediaTek supported via VirGL.</li>
    <li>The <a href="https://f-droid.org/en/packages/com.termux/">Termux</a> app installed via F-Droid (or GitHub).</li>
    <li>The <a href="https://github.com/termux/termux-x11/releases">Termux-X11</a> app or a VNC Viewer installed.</li>
    <li>Approximately 4–8 GB of free storage space.</li>
</ul>

<hr>

<h3>► Installation &amp; Usage</h3>

<h4>1. Run the Installer</h4>
<p>Paste the one-line command below into your Termux terminal and press Enter.</p>
<pre><code>bash -c "$(curl -fsSL https://raw.githubusercontent.com/erfan2255/debian-on-android/main/setup.sh)"</code></pre>

<h4>2. Build Your Ultimate OS</h4>
<p>The script launches the V13.1 interactive wizard. Choose your Display Server (Termux-X11 / VNC), GPU Drivers (Native Adreno KGSL / VirGL / Software), Desktop Environment (XFCE4 / LXQt / i3wm), Browser, AI tools, and optional Windows Gaming stack.</p>

<h4>3. Log In and Pick a Power &amp; GPU Profile</h4>
<p>Restart Termux (or run <code>source ~/.bashrc</code>), open the <strong>Termux-X11</strong> app, and run:</p>
<pre><code>start-x11</code></pre>
<blockquote>You will be greeted by the <strong>OS-Power</strong> menu. Select <code>1</code> (Power Saver), <code>2</code> (Balanced GPU), <code>3</code> (Performance GPU), or <code>4</code> (VirGL Fallback on Adreno), and your desktop will launch!</blockquote>

<h4>4. Useful Commands &amp; Pro-Tips</h4>
<ul>
    <li><strong>Verify GPU Acceleration:</strong> Run <code>gpu-test</code> inside Debian to confirm native Adreno Freedreno/Turnip (or VirGL) OpenGL &amp; Vulkan acceleration is active.</li>
    <li><strong>Update Adreno GPU Drivers:</strong> Run <code>update-gpu-drivers</code> inside Debian anytime to pull the latest Mesa KGSL build.</li>
    <li><strong>Run an App with Zink-over-Turnip:</strong> Run <code>gpu-zink &lt;app&gt;</code> inside Debian if an OpenGL app prefers Zink.</li>
    <li><strong>Audio:</strong> Run <code>start-audio</code> in Termux before launching your desktop.</li>
    <li><strong>Backups:</strong> Run <code>backup-manager</code> in Termux (or <code>backup-home</code> inside Debian) for dated quick user/project backups or full OS snapshots.</li>
    <li><strong>Standalone AI IDEs:</strong> Install Google Antigravity 2.0 (Auto-Latest) &amp; Reasonix Desktop on any Debian/Ubuntu system:
        <pre><code>bash -c "$(curl -fsSL https://raw.githubusercontent.com/erfan2255/debian-on-android/main/install-ai-ides.sh)"</code></pre>
    </li>
</ul>

<hr>

<h3>► What's Included?</h3>
<table width="100%">
    <thead>
        <tr>
            <th align="left">Component</th>
            <th align="left">Description</th>
        </tr>
    </thead>
    <tbody>
        <tr>
            <td><strong>Operating System</strong></td>
            <td>Debian 13 (Trixie) ARM64</td>
        </tr>
        <tr>
            <td><strong>Graphics Drivers</strong></td>
            <td>Native Adreno KGSL (Freedreno + Turnip + Zink), VirGL (Mali/Universal)</td>
        </tr>
        <tr>
            <td><strong>Windows Translation</strong></td>
            <td>Box64, Wine (WoW64), DXVK, VKD3D, D8VK (Optional)</td>
        </tr>
        <tr>
            <td><strong>Desktop Environment</strong></td>
            <td>XFCE 4 / LXQt / i3wm</td>
        </tr>
        <tr>
            <td><strong>Productivity &amp; AI</strong></td>
            <td>Google Antigravity 2.0 &amp; CLI (<code>agy</code>), Cursor, VS Code, Reasonix, Aider, Software Center</td>
        </tr>
    </tbody>
</table>

<hr>

<h3>► Screenshots</h3>
<p>Live hardware-accelerated Debian 13 XFCE desktop verified on <strong>Xiaomi Pad 7</strong> (Snapdragon 7+ Gen 3 — native <strong>Freedreno FD735 OpenGL 4.6</strong>, <strong>Turnip Vulkan 1.4</strong>, and <strong>Zink</strong> active):</p>

<div align="center">
    <img src="Images/GPU_Hardware_Acceleration.png" alt="Live Adreno GPU Acceleration (Freedreno OpenGL 4.6 + Turnip Vulkan 1.4 + Zink)" width="780"/>
    <p><em>Live <code>gpu-test</code>, <code>glxgears</code> (267 FPS Freedreno GL 4.6), <code>vkcube</code> (Turnip Vulkan 1.4), and <code>Turnip + Zink</code> (172 FPS) on Android!</em></p>
    <br/>
    <img src="Images/IMG_20250823_181327.png" alt="Debian info" width="400"/>
    <img src="Images/IMG_20250823_181349.png" alt="Libre Office" width="400"/>
</div>

<hr>

<h3>► Show Your Support</h3>
<p>If you find this project useful, please give it a ⭐ to show your support!</p>

<h3>► License</h3>
<p>This project is licensed under the MIT License. See the <a href="LICENSE">LICENSE</a> file for details.</p>

<hr>
<div align="center">
    <p><strong><a href="https://github.com/erfan2255">github.com/Erfan2255</a></strong></p>
</div>
