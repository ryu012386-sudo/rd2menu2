# RandomDice2Menu.dylib のビルド手順

このフォルダは **そのままビルドできる状態**（テンプレ全ソース＋カスタム `Tweak.xm`／jailed `Makefile`）。
ソース構成: `Tweak.xm` `Menu.mm` `Menu.h` `Macros.h`（substrate include はガード済み）`Obfuscate.h`
`KittyMemory/*` `SCLAlertView/*` `Makefile` `control`。

出力ゴール: **`RandomDice2Menu.dylib`**（arm64・substrate非依存）。

---

## 方法A：GitHub Actions でクラウドビルド（Mac不要・推奨）

Windowsだけで `.dylib` を得る一番簡単な方法。

1. GitHubで空リポジトリを作成。
2. **この `build/` フォルダの中身を、リポジトリのルートに置いて** push
   （`.github/workflows/build-dylib.yml` がルート直下に来るように）。
   ```
   git init
   git add .
   git commit -m "rd2 menu"
   git branch -M main
   git remote add origin https://github.com/<you>/<repo>.git
   git push -u origin main
   ```
3. GitHub → **Actions** タブ → `build-dylib` が自動実行（数分）。
4. 完了後 run を開く → **Artifacts → `RandomDice2Menu-dylib`** をDL。中身が `.dylib`。
   - ログで `file` と `otool -L` を出しており、**arm64 Mach-O かつ substrate 非リンク**を検証済み。

以降は `../README_jailed.md` の [2]注入・[3]sideload へ。

---

## 方法B：WSL（Windows上のLinux）でローカルビルド

1. 管理者PowerShellで WSL 導入（初回のみ・要再起動）:
   ```powershell
   wsl --install -d Ubuntu
   ```
2. Ubuntu起動後、Theos導入:
   ```bash
   sudo apt update && sudo apt install -y build-essential git perl curl rsync
   git clone --recursive https://github.com/theos/theos.git ~/theos
   echo 'export THEOS=~/theos' >> ~/.bashrc && source ~/.bashrc
   # iOS SDK（Linuxはxcrunが無いのでSDKを手動配置）
   curl -L https://github.com/theos/sdks/archive/refs/heads/master.zip -o /tmp/sdks.zip
   unzip -q /tmp/sdks.zip -d /tmp
   mv /tmp/sdks-master/iPhoneOS16.5.sdk $THEOS/sdks/   # 好きなSDK一つでよい
   # Linuxツールチェーン（Swift toolchain based）
   #   参照: https://theos.dev/docs/installation-linux
   ```
   ※ LinuxのTheosはツールチェーン導入がやや手間。`Makefile` の
   `TARGET = iphone:clang:latest:14.0` を、置いたSDKに合わせ
   `iphone:clang:16.5:14.0` 等へ調整。
3. このフォルダで:
   ```bash
   make clean && make
   # 成果物: ./.theos/obj/**/RandomDice2Menu.dylib
   ```

---

## 方法C：macOS でローカルビルド（Xcodeあり）

```bash
git clone --recursive https://github.com/theos/theos.git ~/theos
export THEOS=~/theos
cd <このフォルダ>
make clean && make
# 成果物: ./.theos/obj/**/RandomDice2Menu.dylib
```
macOSは `latest` SDK を Xcode から自動取得するのでSDK手動配置は不要。

---

## ビルド確認（成功の目印）
```
file  RandomDice2Menu.dylib   # => Mach-O 64-bit dynamically linked shared library arm64
otool -l RandomDice2Menu.dylib | grep -i substrate   # => 何も出なければOK（substrate非依存）
```
`substrate` が出る場合は `-D_NO_SUBSTRATE_LINK` が効いていない／`_LIBRARIES += substrate` が残っている。
Makefileを確認（このフォルダのMakefileは対策済み）。
