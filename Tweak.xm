#import "Macros.h"

/***********************************************************************
  RandomDice2 (com.percent.ios.randomdice2 / v1.0.0) Mod Menu
  ---------------------------------------------------------------------
  すべてのオフセットは UnityFramework の RVA（= file offset = VA）。
  setFrameworkName:"UnityFramework" と KittyMemory::getAbsoluteAddress
  により base + offset が自動計算されるため RVA をそのまま渡す。

  各パッチの解析根拠は README / 敵HP・死亡判定_解析レポート_1.0.0.md 参照。

  ⚠ オンライン（協力/対戦）は Photon Quantum の決定論ロックステップ＋
     チェックサム検証のため、これらのローカル改変はデサ(desync)検知される。
     基本はオフライン/検証用。オンライン使用は自己責任。
***********************************************************************/
void setup() {

  // ── God Mode（自機無敵）────────────────────────────────
  // PlayerComp.ConsumeHP @0x9016E68 の b.lt を無条件 b 化し、
  // プレイヤーHP(+0x2B0 SecureInt)の減算を常にスキップ（戻り値は不変）。
  [switches addOffsetSwitch:NSSENCRYPT("God Mode")
    description:NSSENCRYPT("Your HP never decreases (ConsumeHP no-op)")
    offsets: {
      ENCRYPTOFFSET("0x9016E68")
    }
    bytes: {
      ENCRYPTHEX("0x38000014")            // b #0x9016F48
    }
  ];

  // ── One Hit Kill（全敵即死）──────────────────────────────
  // ApplyDamage @0x900F5FC を mov x0,#0 に。被弾後の最終HPを常に0へ。
  [switches addOffsetSwitch:NSSENCRYPT("One Hit Kill")
    description:NSSENCRYPT("Any hit sets enemy HP to 0 (minions + boss)")
    offsets: {
      ENCRYPTOFFSET("0x900F5FC")
    }
    bytes: {
      ENCRYPTHEX("0x000080D2")            // mov x0, #0
    }
  ];

  // ── Boss Nuke（ボス超火力）─────────────────────────────
  // ApplyDamage 対ボス専用ダメージ @0x900F514 を巨大値に。
  // One Hit Kill と排他ではないが、通常は One Hit Kill だけで十分。
  [switches addOffsetSwitch:NSSENCRYPT("Boss Nuke")
    description:NSSENCRYPT("Massive damage to bosses only (+0x4 type==100)")
    offsets: {
      ENCRYPTOFFSET("0x900F514")
    }
    bytes: {
      ENCRYPTHEX("0x8000E0D2")            // mov x0, #0x4000000000000
    }
  ];

  // ── Infinite SP（SP無限 / タダ召喚）──────────────────────
  // ConsumeSP を「常に成功・非消費」、IsSPEnough を「常に足りる」に。
  // SP(SecureInt) = PlayerComp+0x1A4 / salt +0x1AC は書き換えない。
  [switches addOffsetSwitch:NSSENCRYPT("Infinite SP")
    description:NSSENCRYPT("Free summon/upgrade, SP never drops")
    offsets: {
      ENCRYPTOFFSET("0x9016C34"),         // ConsumeSP
      ENCRYPTOFFSET("0x9016C14")          // IsSPEnough
    }
    bytes: {
      ENCRYPTHEX("0x20008052C0035FD6"),   // mov w0,#1 ; ret
      ENCRYPTHEX("0x20008052C0035FD6")    // mov w0,#1 ; ret
    }
  ];

  // ── Board Clear（湧いた敵を即消滅）※任意 ────────────────
  // MinionComp.IsAlive @0x900CEB8 を「常に死亡」に。敵は出現直後に消える。
  // One Hit Kill とは併用非推奨（湧き潰し用途）。
  [switches addOffsetSwitch:NSSENCRYPT("Board Clear (spawn kill)")
    description:NSSENCRYPT("Enemies count as dead instantly (IsAlive=false)")
    offsets: {
      ENCRYPTOFFSET("0x900CEB8")
    }
    bytes: {
      ENCRYPTHEX("0x00008052C0035FD6")    // mov w0,#0 ; ret
    }
  ];
}


/**********************************************************************
   メニュー外観。base64 画像はテンプレ元 Tweak.xm の menuIcon/menuButton
   文字列をそのまま貼るのが確実。空 "" のままだと表示ボタンが出ないことが
   あるので、必ず 50x50 base64 を入れること。
**********************************************************************/
void setupMenu() {

  // このアプリは UnityFramework が実体（IL2CPP）。必須。
  [menu setFrameworkName:"UnityFramework"];

  menu = [[Menu alloc]
            initWithTitle:NSSENCRYPT("Random Dice 2 - Mod Menu")
            titleColor:[UIColor whiteColor]
            titleFont:NSSENCRYPT("Copperplate-Bold")
            credits:NSSENCRYPT("RandomDice2 RE build. Offline/testing use only.")
            headerColor:UIColorFromHex(0xBD0000)
            switchOffColor:[UIColor darkGrayColor]
            switchOnColor:UIColorFromHex(0x00ADF2)
            switchTitleFont:NSSENCRYPT("Copperplate-Bold")
            switchTitleColor:[UIColor whiteColor]
            infoButtonColor:UIColorFromHex(0xBD0000)
            maxVisibleSwitches:5
            menuWidth:260
            menuIcon:NSSENCRYPT("")        // TODO: 50x50 base64 を貼る（元テンプレの文字列でも可）
            menuButton:NSSENCRYPT("")      // TODO: 50x50 base64 を貼る（元テンプレの文字列でも可）
          ];

  setup();
}

// メニューボタンが出ないときは timer の秒数を増やす。
static void didFinishLaunching(CFNotificationCenterRef center, void *observer, CFStringRef name, const void *object, CFDictionaryRef info) {
  timer(5) {
    SCLAlertView *alert = [[SCLAlertView alloc] initWithNewWindow];

    [alert addButton: NSSENCRYPT("OK") actionBlock: ^(void) {
      timer(2) {
        setupMenu();
      });
    }];

    alert.shouldDismissOnTapOutside = NO;
    alert.customViewColor = [UIColor purpleColor];
    alert.showAnimationType = SCLAlertViewShowAnimationSlideInFromCenter;

    [alert showSuccess: nil
            subTitle:NSSENCRYPT("Random Dice 2 - Mod Menu loaded.\nOffline/testing use only.")
              closeButtonTitle:nil
                duration:99999999.0f];
  });
}

%ctor {
  CFNotificationCenterAddObserver(CFNotificationCenterGetLocalCenter(), NULL, &didFinishLaunching, (CFStringRef)UIApplicationDidFinishLaunchingNotification, NULL, CFNotificationSuspensionBehaviorDeliverImmediately);
}
