<div dir="rtl">

<div align="right">
    <a href="README.md">English</a>
</div>

<div align="center">
    <img src="Images/Openlogo-debianV2.svg" alt="Debian Logo" width="100"/>
    <h1>سیستم عامل نهایی - دبیان 13 روی اندروید - آپدیت فوق‌حرفه‌ای V13.1</h1>
    <h3>دستگاه اندرویدی خود را به یک کامپیوتر لینوکس سبک، سریع و شتاب‌یافته با GPU و کنسول اجرای برنامه‌های ویندوز تبدیل کنید</h3>
    <p>یک دستور ساده و تک‌خطی برای نصب یک محیط دبیان سبک، پایدار و دارای شتاب‌دهنده سخت‌افزاری گرافیک همراه با ابزارهای برنامه‌نویسی هوش مصنوعی و شبیه‌ساز اختیاری ویندوز روی دستگاه‌های اندرویدی با Termux.</p>
    <p>
        <img src="https://img.shields.io/github/license/erfan2255/debian-on-android?style=square" alt="License">
        <img src="https://img.shields.io/github/last-commit/erfan2255/debian-on-android?style=square" alt="Last Commit">
        <a href="https://opensource.org"><img src="https://badges.frapsoft.com/os/v1/open-source.svg?v=103" alt="Open Source"></a>
    </p>
</div>

<hr>

<h3>► هدف</h3>
<p>هدف این پروژه ارائه روشی یکپارچه، سبک و کاملاً خودکار برای داشتن یک سیستم عامل دسکتاپ قدرتمند روی اندروید بدون نیاز به دسترسی روت است. این پروژه برای توسعه‌دهندگان، کاربران تبلت (مانند Xiaomi Pad 7 و Poco F3) و علاقه‌مندان به هوش مصنوعی طراحی شده است تا از شتاب‌دهنده سخت‌افزاری بومی پردازنده گرافیکی خود با پایداری بالا استفاده کنند.</p>

<hr>

<h3>► امکانات فوق‌حرفه‌ای (آپدیت V13.1)</h3>
<ul>
    <li><strong>🚀 نصب گرافیکی VIP:</strong> نصب‌کننده TUI تمام‌صفحه با <code>dialog</code>، مدیریت ایمن دکمه Cancel و قابلیت اجرای مجدد بدون خطا.</li>
    <li><strong>⚡ شتاب‌دهنده سخت‌افزاری بومی Adreno (Freedreno + Turnip KGSL):</strong> نصب خودکار درایورهای پچ‌شده Mesa Freedreno و Turnip برای پردازنده‌های Adreno 6xx/7xx/8xx (از جمله <strong>Xiaomi Pad 7 با Adreno 732</strong>) با پشتیبانی بومی OpenGL و Vulkan بدون سربار VirGL، همراه با پشتیبانی VirGL برای GPUهای Mali و دستور کمکی <code>gpu-zink</code>.</li>
    <li><strong>🪶 سبک و پایدار:</strong> نصب پکیج‌های دسکتاپ با <code>--no-install-recommends</code> (XFCE4 / LXQt / i3wm)، قفل کردن درایورهای گرافیکی در برابر بازنویسی ناخواسته توسط <code>apt upgrade</code> و پاک‌سازی خودکار کش پکیج‌ها.</li>
    <li><strong>🤖 گوگل آنتی‌گرویتی ۲.۰ و مرکز هوش مصنوعی:</strong> تشخیص خودکار و نصب جدیدترین نسخه بومی Google Antigravity 2.0 (با ماندگاری لاگین گوگل از طریق <code>--password-store=basic</code>) و CLI رسمی (<code>agy</code>)، به همراه <code>update-antigravity</code>، <code>sync-antigravity</code>، Cursor IDE، VS Code، Reasonix و Aider.</li>
    <li><strong>🎛️ مرکز کنترل دسکتاپ و ویجت ۱-ضربه‌ای:</strong> آیکون Control Center روی دسکتاپ برای تست GPU، سوییچ بین حالت تبلت (DPI 144) و دسکتاپ/مانیتور (DPI 96)، آپدیت آنتی‌گرویتی/درایور GPU و پاک‌سازی کش — به‌علاوه شورتکات‌های آماده <code>~/.shortcuts</code> برای اجرای مستقیم با <strong>Termux:Widget</strong>.</li>
    <li><strong>💾 مدیریت هوشمند بکاپ و بازیابی:</strong> دستور <code>backup-manager</code> در Termux (یا <code>backup-home</code> داخل دبیان) برای بکاپ سریع و تاریخ‌دار از پروژه‌ها و تنظیمات آنتی‌گرویتی یا اسنپ‌شات کامل سیستم.</li>
    <li><strong>🔊 صدای خودکار و کلیپ‌بورد:</strong> دستور <code>start-x11</code> به‌صورت خودکار صدای PulseAudio (موتور بومی AAudio 48kHz اندروید) را فعال می‌کند و <code>xclip</code> برای کپی-پیست روان بین اندروید و لینوکس نصب است.</li>
    <li><strong>🎮 شبیه‌سازی اختیاری ویندوز:</strong> یکپارچه‌سازی خالص ۶۴-بیتی Box64 و Wine (سازگار با ARMv8 و ARMv9 بدون نیاز به armhf) همراه با ابزارهای گرافیکی ۱-کلیکی برای DirectX (DXVK/VKD3D/D8VK)، کتابخانه‌های Visual C++، آماده‌سازی MS Office و اجرای فایل‌های <code>.exe</code> با دابل‌کلیک.</li>
    <li><strong>🛒 مرکز نرم‌افزار دبیان:</strong> نصب برنامه‌های محبوب لینوکس (LibreOffice، Syncthing برای همگام‌سازی زنده PC و تبلت، GitHub CLI <code>gh</code>، VLC، تلگرام، GIMP، Kdenlive، OBS Studio، Blender، Inkscape، Audacity، Geany، Transmission) از طریق رابط گرافیکی تیک‌زدنی.</li>
    <li><strong>🔋 سیستم مدیریت مصرف انرژی و GPU:</strong> جابجایی بین حالت‌های 🟢 ذخیره انرژی (نرم‌افزاری)، 🟡 متعادل (شتاب‌دهنده بومی Adreno KGSL بدون پارگی تصویر / VirGL)، 🔴 عملکرد حداکثری (حداکثر توان GPU + Box64 Dynarec) و حالت جایگزین VirGL.</li>
    <li><strong>📱 دسکتاپ جادویی:</strong> اتصال خودکار <code>/sdcard</code> به نشست دسکتاپ و دسترسی مستقیم به پوشه‌های <code>Downloads</code>، <code>DCIM</code> و <code>Documents</code> اندروید روی دسکتاپ لینوکس.</li>
    <li><strong>👆 بهینه‌سازی‌های لمسی تبلت:</strong> حالت اختصاصی تبلت با مقیاس‌پذیری High DPI (144) و کیبورد مجازی <code>onboard</code> در محیط‌های XFCE4، LXQt و i3wm.</li>
    <li><strong>🌐 مرورگر وب با شتاب‌دهنده سخت‌افزاری:</strong> امکان انتخاب بین Firefox ESR، مرورگر Chromium با پشتیبانی Vulkan، هر دو یا هیچ‌کدام.</li>
</ul>

<hr>

<h3>► پیش‌نیازها</h3>
<ul>
    <li>یک دستگاه اندرویدی (موبایل یا تبلت) — پردازنده‌های اسنپدراگون (Adreno 6xx/7xx/8xx) برای شتاب‌دهنده بومی Freedreno/Turnip پیشنهاد می‌شوند؛ Mali/Exynos/MediaTek از طریق VirGL پشتیبانی می‌شوند.</li>
    <li>برنامه <a href="https://f-droid.org/en/packages/com.termux/">Termux</a> (نصب‌شده از F-Droid یا GitHub).</li>
    <li>برنامه <a href="https://github.com/termux/termux-x11/releases">Termux-X11</a> یا یک برنامه VNC Viewer.</li>
    <li>حدود ۴ تا ۸ گیگابایت فضای ذخیره‌سازی آزاد.</li>
</ul>

<hr>

<h3>► نصب و استفاده</h3>

<h4>۱. اجرای نصب‌کننده</h4>
<p>دستور تک‌خطی زیر را در ترمینال Termux خود وارد کرده و Enter را بزنید.</p>
<div dir="ltr">
<pre><code>bash -c "$(curl -fsSL https://raw.githubusercontent.com/erfan2255/debian-on-android/main/setup.sh)"</code></pre>
</div>

<h4>۲. ساخت سیستم عامل دلخواه</h4>
<p>جادوگر تعاملی V13.1 اجرا می‌شود و می‌توانید سرور نمایش (Termux-X11 / VNC)، درایور گرافیک (Adreno KGSL / VirGL / Software)، محیط دسکتاپ (XFCE4 / LXQt / i3wm)، مرورگر، ابزارهای هوش مصنوعی و شبیه‌ساز ویندوز را انتخاب کنید.</p>

<h4>۳. اجرا و انتخاب پروفایل انرژی و گرافیک</h4>
<p>پس از اتمام نصب، Termux را ببندید و دوباره باز کنید (یا دستور <code>source ~/.bashrc</code> را بزنید)، سپس برنامه <strong>Termux-X11</strong> را باز کرده و در Termux دستور زیر را وارد کنید:</p>
<div dir="ltr">
<pre><code>start-x11</code></pre>
</div>
<blockquote>منوی <strong>OS-Power</strong> نمایش داده می‌شود. می‌توانید حالت <code>1</code> (ذخیره انرژی)، <code>2</code> (متعادل با GPU)، <code>3</code> (عملکرد حداکثری) یا <code>4</code> (حالت جایگزین VirGL) را انتخاب کنید.</blockquote>

<h4>۴. دستورات کاربردی و نکات حرفه‌ای</h4>
<ul>
    <li><strong>تست شتاب‌دهنده گرافیک:</strong> داخل دبیان دستور <code>gpu-test</code> را بزنید تا از فعال بودن شتاب‌دهنده سخت‌افزاری OpenGL و Vulkan مطمئن شوید.</li>
    <li><strong>آپدیت درایورهای GPU اسنپدراگون:</strong> هر زمان خواستید داخل دبیان دستور <code>update-gpu-drivers</code> را اجرا کنید.</li>
    <li><strong>اجرای برنامه با Zink روی Turnip:</strong> اگر برنامه OpenGL خاصی با Zink بهتر اجرا می‌شود، دستور <code>gpu-zink &lt;app&gt;</code> را اجرا کنید.</li>
    <li><strong>صدا:</strong> قبل از اجرای دسکتاپ، در Termux دستور <code>start-audio</code> را وارد کنید.</li>
    <li><strong>بکاپ‌گیری و بازیابی هوشمند:</strong> دستور <code>backup-manager</code> در Termux (یا <code>backup-home</code> داخل دبیان) برای بکاپ سریع و تاریخ‌دار از پروژه‌ها و تنظیمات یا اسنپ‌شات کامل سیستم.</li>
    <li><strong>نصب مستقل ابزارهای هوش مصنوعی:</strong> نصب Google Antigravity 2.0 (آخرین نسخه خودکار) و Reasonix Desktop روی هر دبیان/اوبونتو:
        <div dir="ltr">
        <pre><code>bash -c "$(curl -fsSL https://raw.githubusercontent.com/erfan2255/debian-on-android/main/install-ai-ides.sh)"</code></pre>
        </div>
    </li>
</ul>

<hr>

<h3>► چه چیزهایی در این بسته وجود دارد؟</h3>
<table width="100%">
    <thead>
        <tr>
            <th align="right">مؤلفه</th>
            <th align="right">توضیحات</th>
        </tr>
    </thead>
    <tbody>
        <tr>
            <td><strong>سیستم عامل</strong></td>
            <td>Debian 13 (Trixie) ARM64</td>
        </tr>
        <tr>
            <td><strong>درایورهای گرافیک</strong></td>
            <td>Adreno KGSL بومی (Freedreno + Turnip + Zink)، VirGL (Mali/عمومی)</td>
        </tr>
        <tr>
            <td><strong>اجرای برنامه‌های ویندوز</strong></td>
            <td>Box64، Wine (WoW64)، DXVK، VKD3D، D8VK (اختیاری)</td>
        </tr>
        <tr>
            <td><strong>محیط دسکتاپ</strong></td>
            <td>XFCE 4 / LXQt / i3wm</td>
        </tr>
        <tr>
            <td><strong>بهره‌وری و هوش مصنوعی</strong></td>
            <td>Google Antigravity 2.0 و CLI (<code>agy</code>)، Cursor، VS Code، Reasonix، Aider، مرکز نرم‌افزار</td>
        </tr>
    </tbody>
</table>

<hr>

<h3>► تصاویر</h3>
<p>تصویر واقعی از اجرای زنده دسکتاپ دبیان 13 XFCE با شتاب‌دهنده سخت‌افزاری روی <strong>Xiaomi Pad 7</strong> (اسنپدراگون +7 نسل 3 — فعال بودن بومی <strong>Freedreno FD735 OpenGL 4.6</strong>، <strong>Turnip Vulkan 1.4</strong> و <strong>Zink</strong>):</p>

<div align="center">
    <img src="Images/GPU_Hardware_Acceleration.png" alt="شتاب‌دهنده سخت‌افزاری بومی Adreno روی اندروید" width="780"/>
    <p><em>تست زنده <code>gpu-test</code>، <code>glxgears</code> (۲۶۷ فریم با Freedreno GL 4.6)، <code>vkcube</code> (Turnip Vulkan 1.4) و <code>Turnip + Zink</code> (۱۷۲ فریم) روی اندروید!</em></p>
    <br/>
    <img src="Images/IMG_20250823_181327.png" alt="Debian info" width="400"/>
    <img src="Images/IMG_20250823_181349.png" alt="Libre Office" width="400"/>
</div>

<hr>

<h3>► حمایت از پروژه</h3>
<p>اگر این پروژه برای شما مفید بود، لطفاً با دادن یک ⭐ از آن حمایت کنید!</p>

<h3>► مجوز (License)</h3>
<p>این پروژه تحت مجوز MIT منتشر شده است. برای جزئیات بیشتر فایل <a href="LICENSE">LICENSE</a> را ببینید.</p>

<hr>
<div align="center">
    <p><strong><a href="https://github.com/erfan2255">github.com/Erfan2255</a></strong></p>
</div>

</div>
