;;; init-locales.el --- Configure default locale -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:

(use-package emacs
  :ensure nil
  :custom
  ;; 优化中文/日文/韩文在 visual-line-mode 下的视觉换行效果
  (word-wrap-by-category t)
  :config
  ;; 让时间/星期（如 Org-mode 时间戳）保持英文格式
  (setq system-time-locale "C")
  (set-language-environment "UTF-8")
  (setq default-input-method nil)
  (prefer-coding-system 'utf-8)
  (unless (eq system-type 'windows-nt)
    (setq locale-coding-system 'utf-8)
    (set-selection-coding-system 'utf-8)))


;; ============================================================
;; 跨平台系统输入法自动切换 (sis: Debian 13 & macOS 通用)
;; ============================================================
(use-package sis
  :config
  (let ((sis-ready nil))
    (cond
     ;; --- Debian 13 (Linux) ---
     ((eq system-type 'gnu/linux)
      (cond
       ((executable-find "fcitx5-remote")
        (sis-ism-lazyman-config "1" "2" 'fcitx5)
        (setq sis-ready t))
       ((executable-find "fcitx-remote")
        (sis-ism-lazyman-config "1" "2" 'fcitx)
        (setq sis-ready t))
       ((executable-find "ibus")
        ;; 若用 ibus，切到五笔后在终端跑 `ibus engine`，替换第二个参数
        (sis-ism-lazyman-config "xkb:us::eng" "rime" 'ibus)
        (setq sis-ready t))))
     ;; --- macOS (NS 版 Emacs，通过 macism 切换) ---
     ((eq system-type 'darwin)
      (when (executable-find "macism")
        ;; ⚠️ 替换成你刚在终端用 `macism` 查到的【英文ID】和【五笔ID】
        (sis-ism-lazyman-config
         "com.apple.keylayout.ABC"
         "com.apple.inputmethod.SCIM.WBX"
         'macism)
        (setq sis-ready t))))

    (when sis-ready
      ;; 1. 光标变色提醒：英文时恢复默认（防误触神器） abcd
      (setq sis-default-cursor-color "#ebd8b7") ;; 英文时的光标颜色（不写则沿用主题原本的偏红色）
      (setq sis-other-cursor-color "red")   ;; 中文时的光标颜色
      (sis-global-cursor-color-mode t)

      ;; 2. 尊重模式（核心）：切回 Emacs、按 C-x/C-c、进 minibuffer、回 Evil Normal 模式自动切英文
      ;; 扩展需要拦截的前缀键名单（必须在 sis-global-respect-mode 之前设置）
      (setq sis-prefix-override-keys
            '("C-c" "C-x" "C-h" "M-s" "M-g"))
      (sis-global-respect-mode t)

      ;; 3. 开启行内中英混打模式abce
      (sis-global-inline-mode t)
      ;; 允许在英文状态下，连按【2 次空格】临时进入中文输入区：
      (setq sis-inline-with-other t)
      )))

(provide 'init-locales)
;;; init-locales.el ends here
