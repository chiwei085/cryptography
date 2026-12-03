#import "../lib.typ": *
#import "../figs.typ": *
#import "../chapters/12-signatures.typ": *

#solutions-of(12, [數位簽章])

#solution[
  + #block(breakable: false)[
      MAC 的雙方共享同一把秘密金鑰，產生與驗證都用它，所以能驗證的人也能產生標籤。簽章有一對金鑰，只有持有 $sk$ 的簽署者能簽，任何拿到公開 $vk$ 的人都能驗證。由此簽章多了三個性質。公開可驗證：驗證只看 $vk$，一個人通過的簽章其他人也一定通過。可轉移：簽章可以轉給第三方，由第三方自己驗證。不可否認：只有 $sk$ 的持有者算得出合法簽章，仲裁者用公開的 $vk$ 就能驗證，簽署者無法推說是別人做的。MAC 做不到這點，因為接收者算得出和傳送者一模一樣的標籤。代價是效率，MAC 的標籤較短，運算快兩到三個數量級，雙方能共享金鑰又不需要上述性質時應該用 MAC。
    ]
  + #block(breakable: false)[
      攻擊者是 PPT 演算法，知道所有演算法，一開始拿到 $vk$。它可以適應性地查詢簽章 oracle 多項式次，查過的訊息記在 $Q$。它的限制是不知道 $sk$，而且最後的偽造訊息不能在 $Q$ 中。目標是交出 $m^star in.not Q$ 與能通過驗證的 $sigma^star$。驗證只需要 $vk$，攻擊者自己就能做，所以驗證 oracle 不會提供任何新能力。簽章需要 $sk$，攻擊者只能請挑戰者代簽，所以簽章 oracle 必須保留，它模擬的是攻擊者看過簽署者對各種文件的簽章。
    ]
  + #block(breakable: false)[
      MAC：公司保存 $1000$ 把秘密金鑰，每次更新算 $1000$ 個標籤。簽章：公司保存一把 $sk$，每次更新算一個簽章，所有客戶用同一個 $vk$ 驗證。惡意客戶在 MAC 做法下知道自己那把金鑰，可以替自己產生假更新的合法標籤，事後還能宣稱是公司發的，公司也無法證明不是 (不可否認性失效)。它無法影響其他客戶，因為金鑰各自獨立。簽章做法中惡意客戶只有 $vk$，偽造任何更新都等於攻破簽章。
    ]
]

#solution[
  + #block(breakable: false)[
      #security-game($Sigsforge_(cal(A),Pi)(n)$, adversary: $cal(A)$)[
        + 挑戰者執行 $Gen(1^n)$ 得 $(sk, vk)$，把 $vk$ 交給 $cal(A)$。
        + $cal(A)$ 查詢簽章 oracle，挑戰者回 $sigma sample Sign_sk (m)$，並把配對 $(m, sigma)$ 記進 $Q$ (同一則訊息查詢多次就記多組)。
        + $cal(A)$ 輸出 $(m^star, sigma^star)$。實驗輸出 $1$ 若且唯若 $Vrfy_vk (m^star, sigma^star) = 1$ 且 $(m^star, sigma^star) in.not Q$。
      ]
      $Q$ 記的是訊息與簽章的配對，不只是訊息。對查詢過的訊息給出一個沒見過的合法簽章也算成功，這和強安全 MAC 對 MAC 偽造實驗的修改相同。若 $Sign$ 是隨機化的，同一則訊息查兩次會得到不同簽章，兩組都要記。
    ]
  + #block(breakable: false)[
      在 $Sigforge$ 中成功代表 $m^star$ 沒查詢過，所以 $(m^star, sigma^star)$ 一定不在配對清單中，同一個攻擊者在 $Sigsforge$ 中也成功。兩個實驗給攻擊者的介面相同，因此
      $
        Pr[Sigforge_(cal(A),Pi)(n) = 1] <= Pr[Sigsforge_(cal(A),Pi)(n) = 1],
      $
      強安全時右邊可忽略。
    ]
  + #block(breakable: false)[
      設 $cal(A)$ 在 $Sigsforge$ 中成功。若 $m^star$ 查詢過，挑戰者曾回傳 $m^star$ 的某個合法簽章 $sigma$，唯一性使 $sigma^star = sigma$，於是 $(m^star, sigma^star) in Q$，矛盾。所以成功時 $m^star$ 沒查詢過，這正是 $Sigforge$ 的成功條件，兩個機率相等。BLS 屬於這種情形，正文的命題證明了 $H(m)^x$ 是唯一的合法簽章 (用到 $q$ 是質數)。因此 BLS 在隨機預言模型中也是強安全的。
    ]
]

#solution[
  *不強安全。* 查詢任一 $m$ 得 $sigma || 0$，輸出 $(m, sigma || 1)$。$Vrfy'$ 忽略最後一位，驗證通過，而 $(m, sigma || 1)$ 不在配對清單中。一次查詢，成功機率 $1$。錯在驗證沒有檢查補上的位元，同一個簽章有兩種寫法。

  *安全。* 化約把 $vk$ 原樣轉交，回答查詢時補一個 $0$，最後去掉偽造的最後一位。

  #redfig(
    [$Sigforge$ \ 挑戰者 ($Pi$)],
    [$cal(B)$ (偽造 $Pi$)],
    [$cal(A)$ \ (偽造 $Pi'$)],
    (
      (none, none, [$vk$], [$vk$], [轉交]),
      ([$m$], [$m$], [$sigma$], [$sigma || 0$], [補一個 $0$]),
      ([$(m^star, sigma'^star)$], [$(m^star, sigma^star)$], none, none, [去掉最後一位]),
    ),
  )

  $cal(A)$ 看到的和 $Sigforge_(cal(A),Pi')$ 完全相同，兩邊的查詢集合 $Q$ 相同。$cal(A)$ 成功時 $m^star in.not Q$ 且 $Vrfy_vk (m^star, sigma^star) = Vrfy'_vk (m^star, sigma'^star) = 1$，所以 $cal(B)$ 也成功，$Pr[Sigforge_(cal(A),Pi') = 1] <= Pr[Sigforge_(cal(B),Pi) = 1]$。
]

#solution[
  + #block(breakable: false)[
      $Sigforge^"vrfy"$ 與 $Sigforge$ 相同，只多一個 oracle：輸入 $(m, sigma)$ 回傳 $Vrfy_vk (m, sigma)$。成功條件不變，仍是 $Vrfy_vk (m^star, sigma^star) = 1$ 且 $m^star$ 沒查詢過簽章。不需要任何額外條件。化約者 $cal(B)$ 把 $vk$ 轉交給攻擊者，簽章查詢轉給自己的簽章 oracle，驗證查詢用 $vk$ 自己計算，答案和真實 oracle 完全相同。最後原樣輸出偽造，兩個成功機率相等。
    ]
  + #block(breakable: false)[
      MAC 的驗證需要秘密金鑰，化約者手上沒有，無法如實回答驗證查詢。已知的解法要求 MAC 是決定性的，對查過的訊息用「重算後比對」回答，對新訊息一律答 $0$，並猜哪一次驗證查詢是第一個合法的偽造，界多損失 $q_v + 1$ 倍 ($q_v$ 為驗證查詢次數)。簽章的驗證是公開演算法，化約者沒有這個困難，也沒有任何損失。
    ]
]

#solution[
  *思路。* 外層只攻擊一個方案。化約者要扮演完整的 $Pi$，所以另一個方案的金鑰由化約者自己產生，簽章自己算。

  + #block(breakable: false)[
      #redfig(
        [$Sigforge$ \ 挑戰者 ($Pi_1$)],
        [$cal(B)$ (偽造 $Pi_1$)],
        [$cal(A)$ \ (偽造 $Pi$)],
        (
          (none, none, [$vk_1$], [$(vk_1, vk_2)$], [自己執行 $Gen_2$ \ 得 $(sk_2, vk_2)$]),
          ([$m$], [$m$], [$sigma_1$], [$(sigma_1, sigma_2)$], [$sigma_2 sample Sign_(2, sk_2)(m)$ \ 自己算]),
          ([$(m^star, (sigma_1^star, sigma_2^star))$], [$(m^star, sigma_1^star)$], none, none, [丟掉第二個分量]),
        ),
      )

      $vk_1$ 與自產的 $(sk_2, vk_2)$ 和真實 $Gen$ 同分布，回答也同分布，所以 $cal(A)$ 看到的是 $Sigforge_(cal(A),Pi)$。兩邊的查詢集合相同。$cal(A)$ 成功時兩個分量都通過驗證，特別是 $Vrfy_(1, vk_1)(m^star, sigma_1^star) = 1$，且 $m^star$ 沒查詢過，所以 $Pr[Sigforge_(cal(A),Pi) = 1] <= Pr[Sigforge_(cal(B),Pi_1) = 1]$。$Pi_2$ 安全時對稱地成立，所以只要其中一個安全，$Pi$ 就安全。$Pi_2$ 可能完全不安全，化約完全不依賴它。
    ]
  + #block(breakable: false)[
      不一定。取習題中「補一個位元」的 $Pi_2$，它安全但不強安全。攻擊者查詢 $m$ 得 $(sigma_1, sigma_2 || 0)$，輸出 $(m, (sigma_1, sigma_2 || 1))$。兩個分量都通過驗證，這組配對沒出現過，成功機率 $1$。(a) 的化約搬到 $Sigsforge$ 時在最後一列失效：丟掉第二個分量後，$(m^star, sigma_1^star)$ 正是 $cal(B)$ 收過的配對，不是新的。$Pi$ 的強安全需要兩個方案都強安全。
    ]
  + #block(breakable: false)[
      不安全。前提只保證其中一個安全，設 $Pi_1$ 安全、$Pi_2$ 不安全，例如 $Vrfy_2$ 永遠接受 (這仍是合乎語法且正確的方案)。攻擊者不做任何查詢，輸出 $(m^star, (0, 0))$，第二個分量通過，整體接受，成功機率 $1$。一般地，$Pi_2$ 的任何偽造都能直接變成 $Pi$ 的偽造，第一個分量隨便填。失效的是 (a) 化約的最後一列：$cal(A)$ 成功只保證某一個分量合法，丟掉第二個分量後 $sigma_1^star$ 可能不合法。「任一通過」讓方案和較弱的那一個一樣弱。
    ]

  *精簡寫法。* (a) $cal(B)$ 自產 $(sk_2, vk_2)$，$sigma_1$ 轉問外層，$sigma_2$ 自己算，輸出 $(m^star, sigma_1^star)$。(b) 用不強安全的 $Pi_2$ 改第二個分量。(c) 改成任一通過後，偽造較弱的那一個即可。

  *常見錯誤。* (a) 想向外層要 $sigma_2$，外層只負責 $Pi_1$。(b) 以為 (a) 的化約直接搬到強安全，忽略了 $sigma_1^star$ 可能就是舊的簽章。
]

#solution[
  *思路。* 簽章版和 hash-and-MAC 的唯一差別是攻擊者多拿到 $vk$。照搬兩個化約，確認每個化約者都交得出 $vk'$ 並回答得了簽章查詢。

  + #block(breakable: false)[
      令 $Coll$ 為「存在 $m in Q$，$m != m^star$，使 $H^s (m) = H^s (m^star)$」。
      $
        Pr[Sigforge_(cal(A)',Pi') = 1] <= Pr[Coll] + Pr[Sigforge_(cal(A)',Pi') = 1 and not Coll].
      $

      #redfig(
        [$Hashcoll$ \ 挑戰者],
        [$cal(C)$ (找碰撞)],
        [$cal(A)'$ \ (偽造 $Pi'$)],
        (
          (none, none, [$s$], [$vk' := (vk, s)$], [自己執行 $Gen$ \ 得 $(sk, vk)$]),
          ([$m_i$], none, none, [$Sign_sk (H^s (m_i))$], [自己簽]),
          ([$(m^star, sigma^star)$], [$(m_i, m^star)$], none, none, [找 $H^s (m_i) = H^s (m^star)$]),
        ),
      )

      模擬完美，$Coll$ 發生時 $cal(C)$ 輸出的就是碰撞，所以 $Pr[Hashcoll_(cal(C),Pi_H) = 1] >= Pr[Coll]$。

      #redfig(
        [$Sigforge$ \ 挑戰者 ($Pi$)],
        [$cal(B)$ (偽造 $Pi$)],
        [$cal(A)'$ \ (偽造 $Pi'$)],
        (
          (none, none, [$vk$], [$vk' := (vk, s)$], [自己執行 $Gen_H$ 得 $s$]),
          ([$m_i$], [$H^s (m_i)$], [$sigma_i$], [$sigma_i$], [先雜湊再查詢]),
          ([$(m^star, sigma^star)$], [$(H^s (m^star), sigma^star)$], none, none, [$not Coll$ 時是新訊息]),
        ),
      )

      $not Coll$ 時 $H^s (m^star)$ 不在 $cal(B)$ 查過的訊息中，而 $Vrfy'$ 接受等價於 $Vrfy_vk (H^s (m^star), sigma^star) = 1$，所以 $Pr[Sigforge_(cal(B),Pi) = 1] >= Pr[Sigforge_(cal(A)',Pi') = 1 and not Coll]$。兩項都可忽略。
    ]
  + #block(breakable: false)[
      第一列「把金鑰交給攻擊者」變了。hash-and-MAC 中化約者不能交出 MAC 金鑰，攻擊者手上也沒有金鑰。這裡外層給的 $vk$ 原樣轉交 (第二張圖)，或化約者自己產生 $(sk, vk)$ 後交出 $vk$ (第一張圖)。第一張圖中化約者持有 $sk$，所以簽章查詢自己回答。
    ]
  + #block(breakable: false)[
      攻擊者自己找兩則雜湊值相同的 $m_0 != m_1$ (抗第二原像不保證碰撞難找)，查詢 $m_0$ 的簽章，拿去當 $m_1$ 的簽章。$m_1 in.not Q$，一次查詢，成功機率 $1$。失效的是 $Coll$ 那一項：碰撞由攻擊者主動挑選，而第二原像抗性只處理給定一個隨機輸入、要找另一個同雜湊值輸入的情形。
    ]
  + #block(breakable: false)[
      是。$Coll$ 的定義與第一個化約都不變。強安全的偽造可能有 $m^star in Q$，這時 (a) 定義中的 $m != m^star$ 就用上了：查詢過 $m^star$ 本身不算碰撞。第二個化約改到 $Sigsforge$：$cal(B)$ 的配對清單是 ${(H^s (m_i), sigma_i)}$。$not Coll$ 時，雜湊值等於 $H^s (m^star)$ 的查詢只可能是 $m^star$ 本身的查詢，它們的簽章都不等於 $sigma^star$ (因為 $(m^star, sigma^star) in.not Q$)。所以 $(H^s (m^star), sigma^star)$ 不在 $cal(B)$ 的清單中，$cal(B)$ 在 $Sigsforge$ 中成功。成功條件從「新訊息」轉成「新的 (雜湊值, 簽章) 配對」。
    ]

  *精簡寫法。* 拆 $Coll$。第一項化約者自產 $(sk, vk)$ 自己簽，輸出碰撞。第二項化約者自產 $s$，雜湊後轉給簽章 oracle，輸出 $(H^s (m^star), sigma^star)$。

  *常見錯誤。* 第一項忘了化約者要自己產生 $(sk, vk)$。外層是雜湊的挑戰者，不會提供簽章金鑰，化約者不自己執行 $Gen$ 就答不了簽章查詢。
]

#solution[
  *思路。* MAC 的證明只用到「每個區塊是底層方案的一則訊息」，沒有用到金鑰是秘密的。換成簽章時唯一的差別是 $vk$ 要交給攻擊者。

  + #block(breakable: false)[
      $Sign'_sk (m)$：均勻取 $r in {0,1}^(n\/4)$，把 $m$ 切成 $n\/4$ 位元的 $m_1, dots, m_d$ (最後一塊補 $0$，$ell$ 記原本長度，要求 $ell < 2^(n\/4)$)。令 $w_i := r || ell || i || m_i || 0^(ell(n) - n)$，輸出 $(r, sigma_1, dots, sigma_d)$，$sigma_i sample Sign_sk (w_i)$。$Vrfy'$ 由 $m$ 與 $r$ 重建每個 $w_i$，檢查區塊數正確且每塊 $Vrfy_vk (w_i, sigma_i) = 1$。四個欄位共 $n$ 位元，$ell(n) >= n$ 讓它們放得進一則底層訊息，尾端固定補 $0$ 使編碼單射。
    ]
  + #block(breakable: false)[
      #redfig(
        [$Sigforge$ \ 挑戰者 ($Pi$)],
        [$cal(B)$ (偽造 $Pi$)],
        [$cal(A)'$ \ (偽造 $Pi'$)],
        (
          (none, none, [$vk$], [$vk$], [轉交]),
          ([$m$], [$w_1, dots, w_d$], [$sigma_1, dots, sigma_d$], [$(r, sigma_1, dots, sigma_d)$], [自抽 $r$，切塊、編碼，\ 逐塊查詢並記錄]),
          ([$(m^star, sigma'^star)$], [$(w^star_i, sigma^star_i)$], none, none, [輸出第一個 \ 沒查過的區塊]),
        ),
      )

      令 $Repeat$ 為兩次查詢抽到相同的 $r$。設 $not Repeat$ 且 $cal(A)'$ 成功。若 $r^star$ 不等於任何查詢的 $r$，$w_1^star$ 沒查過。若 $r^star = r_j$，用到 $r^star$ 的區塊只來自第 $j$ 次查詢的訊息 $m^((j))$。長度不同時 $w_1^star$ 的 $ell$ 欄位不同。長度相同時 $m^star != m^((j))$ 在某個區塊 $i$ 不同，$w_i^star$ 沒查過。所以一定有一個新區塊，它的簽章通過驗證，$cal(B)$ 成功。
      $
        Pr[Sigforge_(cal(A)',Pi') = 1] <= Pr[Repeat] + Pr[Sigforge_(cal(B),Pi) = 1] <= q^2 / 2^(n\/4) + Pr[Sigforge_(cal(B),Pi) = 1],
      $
      $q$ 為簽章查詢次數。要改的只有第一列：外層給的 $vk$ 轉交給 $cal(A)'$。MAC 版本中這一列不存在。
    ]
  + #block(breakable: false)[
      不安全。查詢 $m = (a_1, a_2)$ 與 $m' = (b_1, b_2)$，兩則等長，$a_1 != b_1$、$a_2 != b_2$。輸出 $m^star = (a_1, b_2)$ 與 $(sigma_1, sigma'_2)$。區塊 $ell || 1 || a_1$ 與 $ell || 2 || b_2$ 都簽過，驗證通過，$m^star$ 是新訊息。兩次查詢，成功機率 $1$。失效的是 (b) 中「$r^star = r_j$ 則所有區塊來自同一次查詢」這一步，$r$ 的作用就是把同一則訊息的區塊綁在一起。
    ]
  + #block(breakable: false)[
      拿掉 $ell$：查詢 $(a_1, a_2)$ 得 $(r, sigma_1, sigma_2)$，輸出 $m^star = (a_1)$ 與 $(r, sigma_1)$。區塊 $r || 1 || a_1$ 簽過，截短後的訊息是新的，一次查詢，成功機率 $1$。失效的是「長度不同時 $w_1^star$ 不同」。拿掉 $i$：查詢 $(a_1, a_2)$，$a_1 != a_2$，輸出 $(a_2, a_1)$ 與 $(r, sigma_2, sigma_1)$，兩個區塊都簽過，訊息是新的，成功機率 $1$。失效的是「長度相同時不同的區塊位置給出新區塊」。兩者都不安全。和 hash-and-sign 相比，這個構造不需要雜湊函數，代價是簽章長度隨訊息長度線性成長。
    ]

  *精簡寫法。* 區塊 $r || ell || i || m_i$ 補到 $ell(n)$ 位元逐塊簽。化約轉交 $vk$，逐塊查詢，輸出新區塊，界 $q^2\/2^(n\/4) + Pr[Sigforge_(cal(B),Pi) = 1]$。拿掉 $r$ 可拼接，拿掉 $ell$ 可截短，拿掉 $i$ 可換位。

  *常見錯誤。* (b) 只說「一定有新區塊」而沒有分 $r^star$ 是否出現過與長度是否相同。(c) 以為各區塊帶有 $i$ 就能擋住拼接，$i$ 只固定位置，不固定區塊屬於哪一則訊息。
]

#solution[
  + #block(breakable: false)[
      雙線性 $e(g^a, g^b) = e(g, g)^(a b)$：少了它無法把指數的乘積搬到 $GG_T$，DDH 檢查與 BLS 驗證都做不了。非退化 $e(g, g) != 1$：少了它 $e$ 恆等於 $1$，所有檢查永遠通過，沒有任何資訊。可計算：少了它驗證演算法不是多項式時間，方案無法使用。
    ]
  + #block(breakable: false)[
      DDH 給了一個候選答案 $R$，配對檢查 $e(g^a, g^b) = e(R, g)$ 就能判斷它是否正確。CDH 要求產生答案，配對的輸出 $e(g, g)^(a b)$ 在 $GG_T$ 中，不是 $GG$ 中的 $g^(a b)$，從 $GG_T$ 回到 $GG$ 沒有已知的有效率方法。配對能驗證猜測，不能產生猜測。
    ]
  + #block(breakable: false)[
      Gap 指 CDH 與 DDH 難度之間的落差：CDH 困難，DDH 卻容易。Gap-CDH 比 CDH 強 (要求更多)，它要求攻擊者即使能解 DDH，CDH 仍然困難。BLS 的驗證要用配對，所以必須在帶有配對的群中運作，這種群中 DDH 一定容易。「CDH 困難」若只在一般群中被相信，搬到 DDH 容易的群就沒有依據，所以假設要明說 DDH 容易時 CDH 仍然困難。
    ]
]

#solution[
  + #block(breakable: false)[
      區分器輸入 $(g^a, g^b, R)$，檢查 $e(g^a, g^b) = e(R, g)$，相等輸出 $1$。$R = g^(a b)$ 時一定相等。$R = g^z$ 時 $e(R, g) = e(g, g)^z$。$e(g, g) != 1$ 的階整除質數 $q$ 且不是 $1$，所以恰為 $q$，$e(g, g)^z = e(g, g)^(a b)$ 推出 $z equiv a b (mod q)$，機率 $1\/q$。優勢 $1 - 1\/q$。用到 $q$ 是質數的是「$e(g, g)$ 的階恰為 $q$」這一步。
    ]
  + #block(breakable: false)[
      竊聽者拿到 $(g^x, g^y)$ 與 $hat(k)$，檢查 $e(g^x, g^y) = e(hat(k), g)$，相等猜 $hat(k)$ 是真金鑰 ($b' = 0$)，否則猜 $b' = 1$。勝率
      $
        1/2 dot 1 + 1/2 (1 - 1/q) = 1 - 1/(2q).
      $
      第 10 章的定理以 DDH 困難為前提，在這個群中前提不成立，所以定理不適用。
    ]
  + #block(breakable: false)[
      $u, v$ 只在模 $4$ 下確定，$2 u v mod 4$ 只看 $u v mod 2$，而 $u v mod 2$ 由 $u mod 2$、$v mod 2$ 決定，所以定義良好。$e(g^u, g^v) = (t^2)^(u v) = e(g, g)^(u v)$ 是雙線性，$e(g, g) = t^2 != 1$ 是非退化。但 $e(g, g)$ 的階只有 $2$，$e(g, g)^z = e(g, g)^(a b)$ 只推出 $z equiv a b (mod 2)$。例如 $a = b = 1$、$R = g^3$：$e(g, g) = t^2$，$e(g^3, g) = t^6 = t^2$，檢查通過，但 $R != g^(a b) = g$。$R$ 是均勻元素時檢查以機率 $1\/2$ 通過，優勢只剩 $1\/2$。
    ]
]

#solution[
  + #block(breakable: false)[
      $8 = 2^3$，$9 = 2^5$，$e(8, 9) = 2^(15 mod 11) = 2^4 = 16$。$e(2, 2) = 2^1 = 2$，$e(2, 2)^15 = 2^15 = 2^(15 mod 11) = 16$ (在階 $11$ 的群中指數模 $11$)。兩者相同，符合雙線性。
    ]
  + #block(breakable: false)[
      $e(8, 9) = 16$。$R_1 = 16 = 2^4$：$e(16, 2) = 2^4 = 16$，相等，所以 $R_1 = g^(a b)$ ($a b = 15 equiv 4$)。$R_2 = 9 = 2^5$：$e(9, 2) = 2^5 = 32 equiv 9 != 16$，不是。
    ]
  + #block(breakable: false)[
      $g^x = 2^6 = 64 = 2 dot 23 + 18$，所以 $g^x = 18$。$H(m) = 13 = 2^7$，$sigma = 13^6 = 2^(42 mod 11) = 2^9 = 512 = 22 dot 23 + 6$，$sigma = 6$。驗證：$e(6, 2) = e(2^9, 2^1) = 2^9 = 6$，$e(13, 18) = e(2^7, 2^6) = 2^(42 mod 11) = 2^9 = 6$，相等，接受。
    ]
  + #block(breakable: false)[
      $12 = 2^10$，$e(12, 2) = 2^10 = 12$，而 $e(13, 18) = 6$，不相等，拒絕。合法簽章唯一，(c) 已算出它是 $6$，任何其他群元素都會被拒絕。
    ]
]

#solution[
  *思路。* 有配對時，凡是「在 $GG$ 中分辨 $g^(x y)$」的假設都會被配對檢查打破。金鑰要放在配對打不到的地方，也就是 $GG_T$，假設也要寫在 $GG_T$。

  + #block(breakable: false)[
      持有 $a$ 的人算 $e(g^b, g^c)^a$，持有 $b$ 的人算 $e(g^a, g^c)^b$，持有 $c$ 的人算 $e(g^a, g^b)^c$，由雙線性都等於 $e(g, g)^(a b c)$。一輪、共 $3$ 則訊息。只用 Diffie-Hellman 時，三人排成一圈，第一輪各把 $g^a$ 類的值傳給下一人，第二輪各把 $g^(a b)$ 類的值傳給下一人，每人再做一次次方，共兩輪、$6$ 則。

      玩具：$g^a = 2^3 = 8$，$g^b = 2^5 = 9$，$g^c = 2^7 = 13$。
      - $e(9, 13) = 2^(35 mod 11) = 2^2 = 4$，$4^3 = 64 equiv 18$。
      - $e(8, 13) = 2^(21 mod 11) = 2^10 = 12$，$12^5 = 2^(50 mod 11) = 2^6 = 18$。
      - $e(8, 9) = 2^(15 mod 11) = 2^4 = 16$，$16^7 = 2^(28 mod 11) = 2^6 = 18$。
      三人都得到 $18 = 2^(105 mod 11) = 2^6$。
    ]
  + #block(breakable: false)[
      雙線性 DDH：對所有 PPT 區分器 $cal(D)$，$a, b, c, z in ZZ_q$ 均勻，
      $
        abs(Pr[cal(D)(g^a, g^b, g^c, e(g, g)^(a b c)) = 1] - Pr[cal(D)(g^a, g^b, g^c, e(g, g)^z) = 1]) <= negl(n),
      $
      公開參數 $(GG, GG_T, q, g, e)$ 省略。$q$ 是質數時 $e(g, g)$ 生成 $GG_T$，$e(g, g)^z$ 是 $GG_T$ 中的均勻元素。

      #redfig(
        [雙線性 DDH \ 挑戰者],
        [$cal(D)$ (區分器)],
        [$cal(A)$ \ (竊聽者)],
        (
          (none, none, [$(g^a, g^b, g^c, T)$], [$"trans" := (g^a, g^b, g^c)$，\ $hat(k) := T$], [重排]),
          ([$b'$], none, none, none, [$b' = 0$ 表示猜真金鑰]),
        ),
        output: [輸出 $1$ 若且唯若 $b' = 0$],
      )

      $T$ 是真金鑰時 $cal(A)$ 看到 $b = 0$ 的實驗，$T$ 均勻時看到 $b = 1$ 的實驗，所以
      $
        Pr[KE^"eav"_(cal(A),Pi)(n) = 1] & = 1/2 Pr[cal(D) = 1 | T = e(g, g)^(a b c)] + 1/2 (1 - Pr[cal(D) = 1 | T = e(g, g)^z]) \
        & <= 1/2 + 1/2 negl(n).
      $
    ]
  + #block(breakable: false)[
      配對只吃兩個 $GG$ 的元素。攻擊者算得出 $e(g, g)^(a b)$ 這類值，要把 $c$ 也乘進指數得再做一次配對，但 $GG_T$ 上沒有配對可用，檢查做不出來。這只排除了一種攻擊，不是假設成立的證明。雙線性 DDH 和 DDH 一樣是假設，可信度來自目前沒有已知的有效攻擊。
    ]

  *精簡寫法。* 各自算 $e(dot, dot)^("自己的指數")$，一輪 $3$ 則。假設 $(g^a, g^b, g^c, e(g, g)^(a b c))$ 與最後一格換成 $GG_T$ 中均勻元素不可區分，化約只是重排，界 $1\/2 + 1\/2 negl(n)$。

  *常見錯誤。* 把假設寫成在 $GG$ 中區分 $g^(a b c)$。協定的金鑰在 $GG_T$，化約者交出的 $hat(k)$ 和真金鑰不在同一個群，化約圖第一列對不上。而且三個參與者誰也算不出 $g^(a b c)$。
]

#solution[
  + #block(breakable: false)[
      $sk = x$，$vk$ 是群與配對的參數、$H: {0,1}^* -> GG$ 以及 $g^x$，簽章是 $sigma = H(m)^x$。驗證式 $e(sigma, g) = e(H(m), g^x)$ 用到雙線性 (兩邊都等於 $e(H(m), g)^x$)。非退化加上 $q$ 是質數讓等式推出 $sigma = H(m)^x$，所以簽章唯一。可計算讓驗證有效率。
    ]
  + #block(breakable: false)[
      偽造者是 PPT 演算法，拿到 $vk$。它不能自己算 $H$，只能向 $H$ oracle 查詢至多 $q_H$ 次。它可以查詢簽章 oracle 至多 $q_s$ 次，也能自己驗證任何簽章。目標是交出沒查詢過簽章的 $m^star$ 與合法的 $sigma^star$。
    ]
  + #block(breakable: false)[
      藏了 $g^b$ 的訊息化約者簽不出來 (簽章含 $g^(a b)$)，沒藏的訊息被偽造時對它沒有用 (抽不出 $g^(a b)$)。全部都藏，第一次簽章查詢就失敗。全部不藏，偽造永遠沒用。偏向的銅板讓多數訊息不藏、少數訊息藏，$Pr[c = 0] = 1\/(q_s + 1)$ 時成功機率至少 $epsilon_Pi \/ (e(q_s + 1))$，只損失多項式倍。
    ]
  + #block(breakable: false)[
      可程式化：化約者自己決定 $H(m) = g^r$ 或 $g^b g^r$，並記得 $r$。可擷取：化約者看得到每個查詢的訊息，替每則記錄 $r$ 與 $c$，偽造時查得到 $m^star$ 的表項。換成固定的雜湊函數，$H(m)$ 由公開的程式碼決定，化約者無法嵌入 $g^b$，也不知道 $H(m)$ 的離散對數，回答簽章查詢與抽出 $g^(a b)$ 兩步都做不到。
    ]
]

#solution[
  *思路。* 化約要同時做兩件衝突的事：回答簽章查詢 (需要知道 $H(m)$ 的離散對數) 與從偽造抽出 $g^(a b)$ (需要 $H(m^star)$ 含有 $g^b$)。銅板把訊息分成兩類，賭簽章查詢都落在第一類、偽造落在第二類。機率要先固定攻擊者的執行，再算銅板配合的機率。

  *推導。*

  #redfig(
    [$GCDH$ 挑戰者],
    [$cal(B)$ (解 Gap-CDH)],
    [$cal(A)$ \ (偽造 BLS)],
    (
      (none, none, [$(g, g^a, g^b)$], [$vk := (dots, g^a)$], [$g^a$ 當 $vk$]),
      ([$H$ 查詢 $m_i$], none, none, [$h_i$], [查表，新訊息才擲 $c_i$，\ $c_i = 1$：$g^(r_i)$，\ $c_i = 0$：$g^b g^(r_i)$]),
      ([簽章查詢 $m_i$], none, none, [$(g^a)^(r_i)$], [不在表中先建表項，\ $c_i = 0$ 則終止]),
      ([$(m^star, sigma^star)$], [$sigma^star \/ (g^a)^(r^star)$], none, none, [不在表中先建表項，\ $c^star = 1$ 則終止]),
    ),
    output: [輸出 $g^(a b)$],
  )

  兩個世界：真實的 $Sigforge$ 與 $cal(B)$ 的模擬。$g^a$ 均勻，和 $g^x$ 同分布。$h_i$ 是 $g^(r_i)$ 或 $g^(b + r_i)$，$r_i$ 均勻，所以兩者都是均勻元素且和 $c_i$ 獨立，攻擊者看不出 $c_i$。查表保證同一則訊息得到同一個值。$c_i = 1$ 時 $(g^a)^(r_i) = H(m_i)^a$ 是合法簽章。$c^star = 0$ 時，由唯一性合法的 $sigma^star = (g^b g^(r^star))^a = g^(a b) g^(a r^star)$，除掉 $(g^a)^(r^star)$ 得 $g^(a b)$。

  機率：$E_1$ 為簽章查詢都沒碰到 $c_i = 0$，$E_2$ 為 $c^star = 0$。考慮想像執行：銅板照擲、$H$ 照上面回答，簽章查詢一律回答 $H(m)^a$ 且永不終止。$cal(A)$ 在其中看到的和 $Sigforge$ 同分布，銅板和它看到的一切獨立，而 $cal(B)$ 的真實執行在終止前和它相同。固定一份 $cal(A)$ 成功的紀錄 $T$，其中簽過 $d <= q_s$ 則相異訊息，$m^star$ 不在其中，這 $d + 1$ 個銅板獨立於 $T$：
  $
    Pr[E_1 and E_2 | T] = (1 - delta)^d delta >= (1 - delta)^(q_s) delta.
  $
  對成功的紀錄加總得 $epsilon >= (1 - delta)^(q_s) delta dot epsilon_Pi$。取 $delta = 1\/(q_s + 1)$，$(1 - 1\/(q_s + 1))^(q_s) >= 1\/e$，
  $
    epsilon_Pi <= e (q_s + 1) dot epsilon.
  $

  *精簡寫法。* $vk$ 放 $g^a$。$H(m_i)$：查表，新訊息以機率 $delta$ 回 $g^b g^(r_i)$，否則回 $g^(r_i)$。簽章：$c_i = 1$ 回 $(g^a)^(r_i)$，否則終止。偽造：$c^star = 0$ 時輸出 $sigma^star \/ (g^a)^(r^star)$。$h_i$ 均勻且和 $c_i$ 獨立。固定成功紀錄，銅板全配合的機率 $>= (1 - delta)^(q_s) delta >= 1\/(e(q_s + 1))$。

  *常見錯誤。* 宣稱 $E_1$、$E_2$、「$cal(A)$ 成功」獨立直接相乘。攻擊者簽哪些訊息可以和它成不成功相關，例如一半時候不查簽章直接猜新訊息、一半時候查一則後原樣交回，$Pr[E_1] = 1 - delta\/2$ 而 $Pr[E_1 | "成功"] = 1$。另一個錯誤是同一則訊息第二次查詢時重擲銅板，$H$ 就不再是函數，攻擊者查兩次就能看出模擬。
]

#solution[
  + #block(breakable: false)[
      #align(center, table(
        columns: (auto, auto, auto, auto),
        align: center + horizon,
        stroke: 0.5pt + rule,
        inset: 5pt,
        table.header([*步驟*], [*$H$-list 變化*], [*回給攻擊者*], [*終止*]),
        [(1) $H(m_1)$], [新增 $(m_1, 3, g^3 = 8, 1)$], [$8$], [否],
        [(2) 簽 $m_2$], [先新增 $(m_2, 4, g^4 = 16, 1)$], [$18^4 = 4$], [否],
        [(3) $H(m_1)$], [查到舊表項，不擲銅板], [$8$], [否],
        [(4) 偽造 $m_3$], [新增 $(m_3, 2, 9 dot 4 = 13, 0)$], [], [否],
      ))

      $18^4 = (2^6)^4 = 2^(24 mod 11) = 2^2 = 4$。驗證 $m_2$ 的簽章：$e(4, 2) = e(2^2, 2^1) = 2^2 = 4$，$e(16, 18) = e(2^4, 2^6) = 2^(24 mod 11) = 4$，相等。它也等於私鑰 $a = 6$ 時的真簽章 $16^6 = 2^(24 mod 11) = 4$。
    ]
  + #block(breakable: false)[
      $sigma^star = 6$ 是合法的：$13^6 = 2^(42 mod 11) = 2^9 = 6$。輸出 $6 \/ 18^2$。$18^2 = 324 = 14 dot 23 + 2$，所以 $18^2 = 2$，$2^(-1) = 12$ ($2 dot 12 = 24 equiv 1$)，$6 dot 12 = 72 = 3 dot 23 + 3$，輸出 $3$。$g^(a b) = 2^(30 mod 11) = 2^8 = 256 = 11 dot 23 + 3 = 3$，相同。
    ]
  + #block(breakable: false)[
      $3$ 個。攻擊者只查詢了 $1$ 則相異訊息的 $H$，另外兩個是替簽章與偽造補建的。一般至多 $q_H + q_s + 1$ 個。被簽的只有 $m_2$，偽造的是 $m_3$，$m_1$ 的銅板不影響是否終止，所以不終止的機率是 $(1 - delta) delta$。
    ]
]

#solution[
  *思路。* 損失來自化約者賭對的機率。銅板化約賭每則被簽的訊息都沒藏、偽造的訊息有藏，只和 $q_s$ 有關。猜索引賭的是 $m^star$ 在所有雜湊查詢中的位置，和 $q_H$ 有關。

  + #block(breakable: false)[
      $f(delta) = (1 - delta)^(q_s) delta$，
      $
        f'(delta) = (1 - delta)^(q_s - 1) (1 - (q_s + 1) delta),
      $
      在 $delta = 1\/(q_s + 1)$ 由正變負，是最大值，$f(1\/(q_s + 1)) >= 1\/(e(q_s + 1))$。$delta$ 太大時簽章查詢容易碰到 $c = 0$，化約常在中途終止。$delta$ 太小時偽造的訊息很少落在 $c = 0$，偽造多半沒用。
    ]
  + #block(breakable: false)[
      改造：$cal(A)'$ 在每次簽章查詢 $m$ 之前先查詢 $H(m)$，輸出偽造之前先查詢 $H(m^star)$，其餘照 $cal(A)$ 執行。成功機率不變，相異的 $H$ 查詢至多 $Q := q_H + q_s + 1$ 個，$m^star$ 一定在其中。

      #redfig(
        [$GCDH$ 挑戰者],
        [$cal(B)$ (猜索引 $j$)],
        [$cal(A)'$ \ (改造後的偽造者)],
        (
          (none, none, [$(g, g^a, g^b)$], [$vk := (dots, g^a)$], [均勻猜 $j in {1, dots, Q}$]),
          ([$H$ 查詢 $m_i$], none, none, [$h_i$], [第 $j$ 個：$g^b g^(r_j)$，\ 其他：$g^(r_i)$]),
          ([簽章查詢 $m_i$], none, none, [$(g^a)^(r_i)$], [$m_i$ 是第 $j$ 個則終止]),
          ([$(m^star, sigma^star)$], [$sigma^star \/ (g^a)^(r_j)$], none, none, [$m^star$ 不是第 $j$ 個 \ 則終止]),
        ),
        output: [輸出 $g^(a b)$],
      )

      固定成功的紀錄，$m^star$ 是第 $j^star$ 個相異查詢，而且沒被簽過。$j = j^star$ 時簽章查詢碰不到第 $j$ 個，偽造抽得出 $g^(a b)$。所有回答都均勻，$j$ 和紀錄獨立，所以 $epsilon >= epsilon_Pi \/ (q_H + q_s + 1)$。
    ]
  + #block(breakable: false)[
      銅板：損失 $e(q_s + 1) approx 2^(31.44)$，保證 $epsilon_Pi <= 2^(31.44 - 100) = 2^(-68.56)$。猜索引：損失 $q_H + q_s + 1 approx 2^60$，只保證 $epsilon_Pi <= 2^(-40)$。雜湊可以離線大量計算，$q_H$ 通常遠大於 $q_s$，所以只依賴 $q_s$ 的銅板化約有用得多，$2^(-40)$ 在實務上不夠小。兩者都是多項式損失，漸近意義上都證明了安全。
    ]

  *精簡寫法。* (a) $f' = 0$ 得 $delta = 1\/(q_s + 1)$。(b) 先查 $H(m^star)$，猜中索引的機率 $1\/(q_H + q_s + 1)$。(c) $2^(-68.56)$ 對 $2^(-40)$。

  *常見錯誤。* (b) 不改造攻擊者，直接在 $q_H$ 個查詢中猜。攻擊者可能從沒查過 $H(m^star)$，$m^star$ 的表項最後才補建，不在猜測範圍內。
]

#solution[
  *思路。* 簽章是 $m |-> m^x$，對乘法是同態的：$(m_1 m_2)^x = m_1^x m_2^x$，而 $(g^r)^x = (g^x)^r$ 人人算得出。攻擊就是利用這兩點。弱安全的攻擊者面對的是「給 $g^x$ 與 $m = g^b$，算 $g^(x b)$」，這正是 CDH。

  + #block(breakable: false)[
      任選 $r$，令 $m := g^r$，輸出 $sigma := (g^x)^r = g^(x r) = m^x$。零次查詢，成功機率 $1$。
    ]
  + #block(breakable: false)[
      均勻取 $r != 0$，查詢 $m' := m^star g^r$ ($!= m^star$) 得 $sigma' = (m^star)^x (g^x)^r$，輸出 $sigma' \/ (g^x)^r = (m^star)^x$。

      玩具：$g^x = 2^6 = 18$。取 $r = 1$，$m' = 13 dot 2 = 26 equiv 3$。$3 = 2^8$，$sigma' = 3^6 = 2^(48 mod 11) = 2^4 = 16$。$18^(-1) = 9$ ($18 dot 9 = 162 = 7 dot 23 + 1$)，$16 dot 9 = 144 = 6 dot 23 + 6$，輸出 $6$。真正的簽章 $13^6 = 2^(42 mod 11) = 2^9 = 6$，相同。
    ]
  + #block(breakable: false)[
      #redfig(
        [$GCDH$ 挑戰者],
        [$cal(B)$ (解 Gap-CDH)],
        [$cal(A)$ \ (弱安全的偽造者)],
        (
          (none, none, [$(g, g^a, g^b)$], [$vk := (dots, g^a)$，\ $m := g^b$], [直接嵌入]),
          ([$sigma$], [$sigma$], none, none, [原樣交出]),
        ),
      )

      $g^a$、$g^b$ 均勻，和弱安全實驗中的 $vk$、$m$ 同分布。簽章唯一 (證明同正文的命題)，合法的 $sigma$ 一定是 $m^a = g^(a b)$。所以 $Pr[cal(A) "成功"] = Pr[GCDH_(cal(B),cal(G))(n) = 1]$，可忽略。
    ]
  + #block(breakable: false)[
      完整的 BLS 簽的是 $H(m)$。(a) 要找 $m$ 使 $H(m)$ 的離散對數已知，(b) 要找 $m'$ 使 $H(m') = H(m^star) g^r$，隨機預言的輸出彼此獨立且均勻，兩者都只能靠運氣。(c) 的攻擊者不能查詢簽章，化約者不必回答任何簽章，所以可以把 $g^b$ 直接放進唯一的那則訊息。完整的證明要回答簽章查詢，才需要銅板把訊息分成簽得出來與抽得出解答的兩類。
    ]

  *精簡寫法。* (a) $(g^r, (g^x)^r)$。(b) 查詢 $m^star g^r$，除以 $(g^x)^r$。(c) $vk = g^a$、$m = g^b$，合法簽章就是 $g^(a b)$。(d) 雜湊破壞同態，(c) 沒有簽章查詢所以不必賭。

  *常見錯誤。* (b) 直接查詢 $m^star$，那樣 $m^star in Q$，不算偽造。(c) 漏掉唯一性，若合法簽章不只一個，就不能斷言 $sigma = g^(a b)$。
]

#solution[
  *思路。* 先問新 oracle 的回答能不能只用 $vk$ 算出來。能的話，化約照抄 BLS 的證明再加一列模擬。不能的話，看它是否等於或能湊成「對選定的元素做 $x$ 次方」，因為簽章正是 $H(m)^x$。

  + #block(breakable: false)[
      不安全。$H(m^star)^x = (g^(h(m^star)))^x = (g^x)^(h(m^star))$，從 $vk$ 與公開的 $h$ 直接算出，零次簽章查詢，成功機率 $1$。失效的是可程式化：$H(m)$ 的離散對數 $h(m)$ 人人知道，化約者無法嵌入 $g^b$。防碰撞性在這裡沒有幫助，這個攻擊根本不用到碰撞。
    ]
  + #block(breakable: false)[
      安全。$cal(O)(u) = e(u, g)^x = e(u, g^x)$，只用 $vk$ 就算得出來。化約照 BLS 的證明，多一列：

      #redfig(
        [$GCDH$ 挑戰者],
        [$cal(B)$ (解 Gap-CDH)],
        [$cal(A)$ \ (偽造者)],
        (
          (none, none, [$(g, g^a, g^b)$], [$vk := (dots, g^a)$], [同 BLS 的證明]),
          ([$cal(O)$ 查詢 $u$], none, none, [$e(u, g^a)$], [用 $vk$ 直接算，\ 不需要 $a$]),
          ([$H$、簽章、偽造], none, none, none, [同 BLS 的證明]),
        ),
        output: [輸出 $g^(a b)$],
      )

      回答和真實服務完全相同，也和銅板無關，所以銅板的分析不變，界仍是 $epsilon_Pi <= e(q_s + 1) epsilon$。這個 oracle 的輸出在 $GG_T$，它無法給出 $GG$ 中的 $u^x$。
    ]
  + #block(breakable: false)[
      不安全。ElGamal 解密為 $(c_1, c_2) |-> c_2 \/ c_1^x$。查詢 $u := H(m^star)$，向解密服務送 $(u, 1)$，得到 $u^(-x)$，取反元素得 $u^x = H(m^star)^x$。一次解密查詢、零次簽章查詢，成功機率 $1$。解密服務本身就是「對任何元素做 $x$ 次方」的 oracle，化約不知道 $a$，模擬不了它，BLS 證明中「每個回答都能自己算」這一步失效。同一把私鑰不應同時用於兩種用途。
    ]
  + #block(breakable: false)[
      仍不安全。攻擊者知道自己查過哪些雜湊值 (至多 $q_H$ 個)，選 $s in ZZ_q$ 使 $u g^s$ 不在其中 ($q > q_H$ 時必定存在，例如逐一嘗試)，送出 $(u g^s, 1)$，得到 $(u g^s)^(-x)$。取反元素得 $u^x (g^x)^s$，再除以 $(g^x)^s$ 得 $u^x$。一次解密查詢，成功機率 $1$。過濾只擋字面上相同的輸入，$x$ 次方是同態的，攻擊者改問相關的點，問完再把關係拿掉。
    ]

  *精簡寫法。* (a) $(g^x)^(h(m^star))$，可程式化失效。(b) $e(u, g^x)$ 由 $vk$ 可算，安全。(c) 送 $(H(m^star), 1)$ 再取反元素。(d) 送 $(H(m^star) g^s, 1)$，再除掉 $(g^x)^s$。

  *常見錯誤。* (b) 以為多了 oracle 就一定不安全，沒先檢查它能不能由 $vk$ 模擬。(d) 以為過濾掉 $H(m^star)$ 就擋住了 (c)，忽略了同態讓攻擊者能改問一個無關的點。
]
