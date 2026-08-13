# RandomDice2 Mod Menu - JAILED (非脱獄) 用ビルド
# 出力: substrate非依存の RandomDice2Menu.dylib（IPAに注入して使う）
#
# ポイント:
#   - substrate をリンクしない（KittyMemory が mach_vm_remap 経路に自動フォールバック）
#   - -D_NO_SUBSTRATE_LINK で substrate.h の include 自体を無効化
#   - %hook は未使用・%ctor のみなので Substrate ランタイム不要
#
# 前提: Theos（macOS / Linux / Windows は WSL）。Windows 単体なら WSL でビルド。
# ビルド後の dylib は  ./.theos/obj/RandomDice2Menu.dylib  に出来る。

ARCHS = arm64            # arm64e が要るなら追加
DEBUG = 0
FINALPACKAGE = 1
FOR_RELEASE = 1
IGNORE_WARNINGS = 1

TARGET = iphone:clang:latest:14.0   # 実機の最低iOS。必要に応じ調整（例 15.0）

## sources ##
PROJ_COMMON_FRAMEWORKS = UIKit Foundation Security QuartzCore CoreGraphics CoreText
KITTYMEMORY_SRC = $(wildcard KittyMemory/*.cpp)
SCLALERTVIEW_SRC = $(wildcard SCLAlertView/*.m)
MENU_SRC = Menu.mm

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = RandomDice2Menu

# substrate を切る決定的フラグ
RandomDice2Menu_CFLAGS  = -fobjc-arc -D_NO_SUBSTRATE_LINK
RandomDice2Menu_CCFLAGS = -std=c++11 -fno-rtti -fno-exceptions -DNDEBUG -D_NO_SUBSTRATE_LINK
RandomDice2Menu_CFLAGS  += -w
RandomDice2Menu_CCFLAGS += -w

RandomDice2Menu_FILES = Tweak.xm $(MENU_SRC) $(KITTYMEMORY_SRC) $(SCLALERTVIEW_SRC)

# ★ substrate はリンクしない（この行を「入れない」のが肝）
# RandomDice2Menu_LIBRARIES += substrate

RandomDice2Menu_FRAMEWORKS = $(PROJ_COMMON_FRAMEWORKS)

# 注入用に install name を実行ファイル相対にしておく（inject 時に楽）
RandomDice2Menu_LDFLAGS = -install_name @executable_path/Frameworks/RandomDice2Menu.dylib

include $(THEOS_MAKE_PATH)/tweak.mk
