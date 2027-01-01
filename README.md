# 裂界对决 · Rift Duel 全阵容版

Godot 4.5.2 制作的中文单机 2D 格斗游戏。根据玩家上传的两张插画改编 24 个角色和形态，保留四位原创斗士。28 个可选位可以跨组对战或选同一人。Windows 版双击 RiftDuel-Complete.exe。安卓安装 RiftDuel-Android.apk 后可离线游玩。手机浏览器版从局域网载入。同屏 PVP 可用双触控区或电脑键盘，无网络对战。

## 手机横屏版

- **安卓**　安装包支持 arm64-v8a 和 armeabi-v7a，最低 Android API 24。使用本地测试签名，未上架应用商店。手机支持安装本地应用时可直接在系统文件管理器中打开 APK。安装后无需局域网服务。
- **iPhone 或安卓浏览器**　在电脑上完整解压手机浏览器包，双击 Play-On-Phone.cmd，保持窗口打开。手机和电脑连接同一可信 Wi-Fi，用相机扫“浏览器横屏游玩”，在 Safari 或 Chrome 里打开并横过手机。也可输入窗口中的地址。第一次要下载约 122 MB 的游戏和引擎，浏览器需支持 WebGL 2 和 WebAssembly。iPhone 没有原生安装包，尚未进行真机兼容性测试。
- **局域网连接**　启动器使用电脑上的 Python 3。装有 ReportLab 时显示二维码，否则可直接使用网址。若手机无法连接，请确认 Wi-Fi 允许同网设备互访，且电脑允许 Python 在相应专用网络接收入站连接。启动器只提供指定游戏资源及同目录可选 APK。关闭窗口即停止共享，每次重开请使用新地址。未对公网发布。
- **手机选角**　点作品名切换分组。先点 1P 角色，再点对手。点下方双方信息栏可指定当前选角方。点“满能量练习”可立即体验奥义。
- **战斗**　推摇杆左右移动，上推跳跃，下拉防御。点冲刺可短暂闪避，连点轻击可三连，重击能击飞。技能消耗 25 能量，奥义消耗 100。按暂停可继续、重新开始或返回选角。练习中有单独复位按钮。
- **同屏双人**　点 PVP 后开始对战，两侧出现镜像摇杆和按键。建议使用支持至少四点触控的大屏手机或平板。1P 操作左半区，2P 操作右半区。

## 手机端构建

Godot 4.5.2 标准模板对应 Android、PhoneWeb 导出预设。安装匹配模板，配置 JDK 17 与 Android SDK 后即可导出。内置的 Android 预设导出未签名文件，需用自己的密钥完成对齐、签名与验证。源码不含私钥。浏览器版使用单线程模板，网页目录名为 PhoneWeb，入口为 index.html。将 tools/Play-On-Phone.cmd 及 tools/phone_server.py 放在 PhoneWeb 的上一级目录即可共享。Android 工具链可参照 [Godot Android 导出文档](https://docs.godotengine.org/en/4.5/tutorials/export/exporting_for_android.html)，浏览器运行环境见 [Godot Web 导出文档](https://docs.godotengine.org/en/4.5/tutorials/export/exporting_for_web.html)。

触控逻辑位于 scripts/touch_pad.gd，界面和输入在 scripts/arena.gd，战斗共用 scripts/duel.gd。手机使用 Noto Sans SC 的字体子集 Rift SC，许可见 art/OFL.txt。增加字符后可使用安装了 fontTools 的 Python 运行 tools/subset_font.py，参数为 Noto Sans SC 可变字体的路径。

```powershell
godot --headless --script tests/phone_test.gd
godot --resolution 1560x720 --audio-driver Dummy --script tests/phone_test.gd -- --touch
godot --headless --export-release Android dist/unsigned.apk
New-Item -ItemType Directory -Force dist/PhoneWeb
godot --headless --export-release PhoneWeb dist/PhoneWeb/index.html
python -B tests/browser_phone.py
```

浏览器测试需预装 Playwright 和 Chromium。手机测试用 Godot 输入事件覆盖左右摇杆、跳跃、防御、多指攻击、练习、暂停、选角和双人操作。

## 第一次玩

1. 用 A、D 选择 1P，左右方向键选择对手。按 Q、E 切换角色组，切组保留双方已选角色。鼠标左键依次设置双方，右键指定对手。按 V 切换落日神社与雷雨港湾。
2. Tab 切换人机和双人，C 选择新手、标准或高手，Enter 开战。想马上试奥义，选角时按 T 开始练习，再按 I。练习中 R 复位。
3. 每局 99 秒，先拿两局获胜。时间到以剩余生命值判胜负，平局重赛。
4. 选角界面按 F1 查看招式，招式表也支持 Q、E 翻页。Esc 暂停，暂停时按退格键返回选角。M 静音，F11 全屏，F2 减少闪光和震动。

| 动作 | 1P | 2P |
|---|---|---|
| 左右移动 | A / D | ← / → |
| 跳跃、按住防御 | W、S | ↑、↓ |
| 轻击、重击、冲刺 | J、K、L | 1、2、3 |
| 技能、奥义 | U、I | 4、5 |

2P 支持键盘上排数字和小键盘数字。部分键盘同时按键过多会漏键。游戏使用系统中文字体，推荐微软雅黑。

## 选角分组

| 页签 | 角色 |
|---|---|
| 龙珠 | 孙悟空、贝吉塔、孙悟饭、特兰克斯、神龙 |
| 火影忍者 | 鸣人、佐助、卡卡西、春野樱、九尾 |
| 进击的巨人 | 艾伦、三笠、利威尔、阿尔敏、进击的巨人 |
| Fate 英灵 | 阿尔托莉雅、吉尔伽美什、迪卢木多、兰斯洛特、伊斯坎达尔 |
| Fate 御主 | 韦伯、卫宫切嗣、爱丽丝菲尔、言峰绮礼 |
| 原创 | 曜拳、雾隐、赤枭、紫冕 |

图一里金发短发的调查兵按阿尔敏处理。艾伦与进击的巨人各占一个位置。神龙、九尾可独立选择。图二中的双牛随战车出场，韦伯能召唤伊斯坎达尔。火影岩雕像作为原图环境元素处理。

## 连招与反击

靠近对手后，轻击命中瞬间再按轻击，可连打三次。第二下也可以接重击浮空，或用技能收尾。冲刺起步有短暂无敌，跳起后还能在空中冲刺一次。生命条下的金线是防御值，耗尽会短暂失去行动力。下方四格能量每格 25 点，技能耗一格，奥义耗四格。攻防和时间流逝都能充能。

### 本次新增

| 斗士 | 技能 | 奥义 | 用法 |
|---|---|---|---|
| 贝吉塔 | 大爆炸攻击 | 终极闪光 | 单手轰出蓝色气弹。金色光束可跳过。 |
| 孙悟饭 | 魔闪光 | 父子龟派气功 | 短蓄力发射魔闪光。父子合力贯穿前方。 |
| 特兰克斯 | 燃烧攻击 | 闪光斩击 | 火球牵制，近身连斩后以掌心炮收尾。 |
| 神龙 | 龙吟 | 神龙许愿 · 复生 | 龙吟震地。首次许愿可抵消一次致死伤害。 |
| 三笠 | 双刃突袭 | 雷枪 · 齐射 | 飞索突进后双斩。离开雷枪交汇点。 |
| 利威尔 | 立体机动斩 | 回转斩 | 飞索突进三连。回转斩会追击到起跳点。 |
| 阿尔敏 | 信号弹 | 超大型巨人 | 信号弹呼叫炮击。变身前远离爆心。 |
| 进击的巨人 | 硬质化 | 硬质化 · 崩拳 | 硬化冲锋能扛住攻击，崩拳会击飞对手。 |
| 卡卡西 | 雷切 | 万花筒 · 神威 | 雷切近身突刺。神威会把目标拉入漩涡。 |
| 春野樱 | 樱花冲 | 百豪之术 | 怪力震碎地面。百豪解印可回血并追击。 |
| 九尾 | 查克拉之爪 | 尾兽玉 | 伸出查克拉巨爪。远离紫黑色爆心。 |
| 韦伯 | 魔术支援 | 令咒 · 征服王 | 以术式削弱防御。三道令咒召来骑兵。 |
| 伊斯坎达尔 | 神威车轮 | 王之军势 | 牛车碾过前方，军势分三波冲锋。 |
| 卫宫切嗣 | 固有时制御 | 起源弹 | 加速突进射击。起源弹命中会削减能量。 |
| 爱丽丝菲尔 | 银丝使魔 | 银之鹰 · 束缚 | 银丝结成猎鹰。束缚结束前无法冲刺。 |
| 言峰绮礼 | 黑键 | 八极拳 · 靠山崩 | 黑键齐射。八极拳近身后以靠击收尾。 |

高速突进、硬直、伤害和回复数值均为本作的格斗规则。神龙每回合第一次许愿后，致命伤触发 158 生命值的复生和短暂无敌。春野樱百豪解印后分三次最多回复 96 点。进击的巨人硬质化期间能承受普通攻击，奥义仍然有效。切嗣的起源弹每次有效命中消减 26 点能量，末次命中后约 1.47 秒内无法回能。爱丽丝菲尔的银丝约束冲刺，末次命中后持续约 1.62 秒。对手的防御或冲刺闪避成功时可以避免上述命中附加效果。

### 保留阵容

| 斗士 | 技能 | 奥义 |
|---|---|---|
| 孙悟空 | 气功弹 | 龟派气功，六段蓝色光束 |
| 漩涡鸣人 | 影分身之术 | 风遁·螺旋手里剑，分身配合定点引爆 |
| 艾伦 | 立体机动 | 进击的巨人，化身巨人即将出拳时冲刺撤离 |
| 宇智波佐助 | 豪火球之术 | 千鸟，蓄雷突刺后连续放电 |
| 阿尔托莉雅 | 风王铁槌 | 誓约胜利之剑，挥落金色圣剑 |
| 吉尔伽美什 | 宝具投射 | 王之财宝，多角度宝具齐射 |
| 迪卢木多 | 必灭的黄蔷薇 | 破魔的红蔷薇，九段追击 |
| 兰斯洛特 | 魔剑重斩 | 无毁的湖光，魔剑围攻 |
| 曜拳 | 烈阳弹，远程火球 | 焚天贯日炮，前方六段贯穿光束 |
| 雾隐 | 双影袭，两道突进分身 | 千影·瞬狱，围攻锁定区域八次 |
| 赤枭 | 飞索突刺，快速贴身挑飞 | 绯空十字斩，空中连斩后俯冲 |
| 紫冕 | 星落剑，延迟落剑 | 王庭·万剑裁决，剑雨和巨剑终击 |

## 改编说明

插画是角色与服饰的参考。动作帧、技能组合、战斗数值和奥义演出专为本作设计。神龙的龙吟和复生、韦伯的魔术支援、阿尔敏的信号弹支援等包含格斗化改编。角色与招式名称沿用常见中译，部分连续技以本作的演出命名。

招式取材参考了《龙珠》的[沙鲁之战](https://en.dragon-ball-official.com/news/01_1257.html)和[神龙许愿](https://en.dragon-ball-official.com/news/01_4593.html)、《火影忍者》的[第七班与忍界大战](https://naruto-official.com/en/news/01_1342)及[尾兽的力量](https://naruto-official.com/en/news/01_1896)。阿尔敏的变身参考[港口战斗](https://comicbook.com/anime/news/attack-titan-season-4-66-spoilers-titan-fight-war-hammer-jaw-colossal-beast/)。Fate/Zero 参考[爱丽丝菲尔的炼金术](https://www.baka-tsuki.org/project/index.php?title=Fate%2FZero%3AAct_7_Part_1)、[韦伯的令咒](https://ginnodangan.wordpress.com/2012/06/10/fatezero-23/)、[征服王的军势](https://www.baka-tsuki.org/project/index.php?title=Fate%2FZero%3AAct_15_Part_4)以及[切嗣与绮礼的对战](https://www.tmdict.com/en/su.super-bajiquan)。

## 工程与测试

在 Godot 4.5.2 标准版中导入 project.godot，按 F5 运行。角色参数在 scripts/roster.gd，战斗判定在 scripts/duel.gd 及 scripts/signatures.gd，输入和界面在 scripts/arena.gd，绘制与特效在 scripts/art.gd、scripts/effects.gd 和 scripts/legend_effects.gd。美术位于 art，内置 image_gen 的提示词见 docs/art-prompts.md、docs/crossover-prompts.md 和 docs/complete-prompts.md。角色外形和招式按插画改编，动作、时序与伤害为游戏设计。对战曲由 Sound 生成，短打击音效由游戏合成。引擎许可见发行包的 Godot-LICENSE.txt。

从工程目录运行以下命令，godot 可换成本机 Godot 控制台程序路径。

```powershell
godot --headless --import
godot --headless --script tests/duel_test.gd
godot --resolution 1440x810 --audio-driver Dummy --fixed-fps 60 --script tests/render.gd
```

Windows x64 单文件导出使用 Windows Desktop 预设。安装与编辑器版本匹配的标准导出模板后，即可导出到 dist/RiftDuel-Complete.exe。

## 实录

tests/reel.gd 驱动选角界面和练习模式。实录中新增的 16 个可选位依次释放技能和奥义。物理频率 60 Hz，录像每秒 30 帧，时长 66.5 秒。逐帧操作和命中时间见 docs/route.tsv，第一列单位为物理帧。

```powershell
New-Item -ItemType Directory -Force .work
godot --resolution 1280x720 --fixed-fps 30 --write-movie .work/complete.avi --quit-after 2010 --script tests/reel.gd
```
