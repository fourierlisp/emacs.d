;;; init-editing-utils.el --- Day-to-day editing helpers  -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:

(use-package unfill
  :bind (("M-Q" . unfill-paragraph)))


(use-package elec-pair
  :ensure nil
  :hook (after-init . electric-pair-mode))


(use-package emacs
  :ensure nil
  :init
  ;; 确保运行时目录存在(尤其是auto-save-file-name-transforms不会自动创建目录)
  (dolist (var-dir '("var/autosave/"
		     "var/backup/"
		     "var/auto-save-list/"))
    (make-directory (locate-user-emacs-file var-dir) t))

  ;; 批量解锁默认被禁用的聚焦（Narrowing）与选区大小写转换命令
  (dolist (cmd '(narrow-to-region narrow-to-page narrow-to-defun
                                  upcase-region downcase-region))
    (put cmd 'disabled nil))
  :custom
  ;; 界面与光标
  (blink-cursor-interval 0.4)
  (buffers-menu-max-size 30)
  (column-number-mode t)
  (truncate-lines nil)
  (truncate-partial-width-windows nil)
  (fill-column 85)
  ;; 编辑、搜索与滚动
  (case-fold-search t)
  (indent-tabs-mode nil)
  (mouse-yank-at-point t)
  (save-interprogram-paste-before-kill t)
  (scroll-preserve-screen-position 'always)
  (set-mark-command-repeat-pop t)
  ;; 彻底禁用锁文件（防止 .# 死链接干扰开发工具/构建监听器）
  (create-lockfiles nil)
  ;; 自动保存文件与崩溃恢复索引（集中存进 var/）
  (auto-save-default t)
  (auto-save-file-name-transforms
   `((".*" ,(locate-user-emacs-file "var/autosave/") t)))
  (auto-save-list-file-prefix
   (locate-user-emacs-file "var/auto-save-list/.saves-"))
  ;; 多版本备份(集中存进 var/backup/)
  (make-backup-files t)
  (backup-directory-alist
   `(("." . ,(locate-user-emacs-file "var/backup/"))))
  (backup-by-copying t)   ;; 复制旧文件做备份（保留原文件 inode，不破坏硬链接与所有者
  ;; /属组）
  (version-control t)        ;; 开启数字多版本备份（.~1~, .~2~...）
  (kept-new-versions 5)      ;; 保留最新 5 个版本
  (kept-old-versions 2)      ;; 保留最早 2 个版本
  (delete-old-versions t)    ;; 超出数量的旧版本自动静默清理
  ;; 在左侧边缘栏显示文件首尾与滚动指示符
  (indicate-buffer-boundaries 'left)

  :bind
  ("M-Z" . zap-up-to-char)
  ("C-." . set-mark-command)
  ("C-x C-." . pop-global-mark))


;; 书签路径（内置模块，按需延迟加载）
(use-package bookmark
  :ensure nil
  :defer t
  :custom
  (bookmark-default-file (locate-user-emacs-file ".bookmarks.el")))


;; Ediff 窗口布局（内置模块，按需延迟加载）
(use-package ediff
  :ensure nil
  :defer t
  :custom
  (ediff-split-window-function #'split-window-horizontally)
  (ediff-window-setup-function #'ediff-setup-windows-plain))


;; 鼠标悬停提示延迟（内置模块，按需延迟加载）
(use-package tooltip
  :ensure nil
  :defer t
  :custom
  (tooltip-delay 1.5))


;; 选中文字后输入直接替换（替代原来的 after-init-hook）
(use-package delsel
  :ensure nil
  :hook (after-init . delete-selection-mode))


;; 自动同步磁盘上的外部文件改动
(use-package autorevert
  :ensure nil
  :hook (after-init . global-auto-revert-mode)
  :custom
  (global-auto-revert-non-file-buffers t)
  (auto-revert-verbose t)
  ;; 原生置空状态栏提示文字，无需安装第三方 diminish 包即可隐藏 " ARev"
  (auto-revert-mode-text "")
  ;; 关键修复：在软链接 + Dropbox 环境下关闭文件通知，改用定时轮询时间戳（100% 稳定）,
  ;; 以后上了git再删
  (auto-revert-use-notify nil)
  (auto-revert-interval 5)) ;; 每 5 秒检查一次（默认 5 秒）


;; 超长行文件卡顿防护（Emacs 27.1+ 内置）
(use-package so-long
  :ensure nil
  :hook (after-init . global-so-long-mode))


;; Newline behaviour: Shift + RET
(defun sanityinc/newline-at-end-of-line ()
  "Move to end of line, enter a newline, and reindent."
  (interactive)
  (move-end-of-line 1)
  (newline-and-indent))

(keymap-global-set "S-<return>" #'sanityinc/newline-at-end-of-line)

;; 行号显示（Emacs 26.1+ 内置，使用标准库名 display-line-numbers）
(use-package display-line-numbers
  :ensure nil
  :hook ((prog-mode yaml-mode yaml-ts-mode) . display-line-numbers-mode)
  :custom
  (display-line-numbers-width 3))


;; 编程模式下的列宽参考竖线（Emacs 27.1+ 内置）
(use-package display-fill-column-indicator
  :ensure nil
  :hook (prog-mode . display-fill-column-indicator-mode)
  :custom
  (display-fill-column-indicator-character ?|)
  )


;; Rainbow Delimiters
(use-package rainbow-delimiters
  :ensure t
  :hook (prog-mode . rainbow-delimiters-mode)) 

(use-package symbol-overlay
  :ensure t
  :diminish
  :custom
  ;; 光标停顿多久后自动触发浅色感应高亮（默认是 0.5 秒，改到 0.2 更灵敏）
  (symbol-overlay-idle-timer 0.2)
  :hook (prog-mode html-mode yaml-mode conf-mode)
  :bind (:map symbol-overlay-mode-map
         ("M-i" . symbol-overlay-put)
         ("M-I" . symbol-overlay-remove-all)
         ("M-n" . symbol-overlay-jump-next)
         ("M-p" . symbol-overlay-jump-prev)))


;; 把换页符 ^L (\f) 渲染为漂亮的水平分割线
(use-package page-break-lines
  :ensure t
  :diminish
  :hook (after-init . global-page-break-lines-mode))


;; 内置括号配对高亮增强
(use-package paren
  :ensure nil
  :hook (after-init . show-paren-mode)
  :custom
  ;; 当配对的左括号远在屏幕上方看不见时，直接在窗口左上角浮现出左括号所在行的代码！
  (show-paren-context-when-offscreen 'overlay))


;; 开启内置按键连击模式（减少重复按 C-x 等前缀键）
(use-package repeat
  :ensure nil
  :hook (after-init . repeat-mode))


;; 在帮助菜单中增加 C-h A 用于查看光标处文字的字体与颜色样式
(use-package help
  :ensure nil
  :bind (:map help-map
              ("A" . describe-face)))


;; 屏幕内“指哪打哪”的光标瞬移神器
(use-package avy
  :bind ("C-;" . avy-goto-char-timer)
  :custom
  ;; 停手 0.3 秒后立刻弹出跳转标签（默认是 0.5 秒，改小后手感更跟手）
  (avy-timeout-seconds 0.3)
  ;; 弹出标签时，把屏幕其他文字临时变灰，让彩色的跳转标签更醒目
  (avy-background t))


;; 多光标同时编辑（影分身神器）
(use-package multiple-cursors
  :bind (("C-<" . mc/mark-previous-like-this)
         ("C->" . mc/mark-next-like-this)
         ("C-c C-<" . mc/mark-all-like-this)))


;; M-m : back-to-identation


;; 整行（或选中代码块）上下平移与一键克隆
(use-package move-dup
  :bind (("M-S-<up>" . move-dup-move-lines-up)
         ("M-S-<down>" . move-dup-move-lines-down)
         ("C-c d" . move-dup-duplicate-down)
         ("C-c u" . move-dup-duplicate-up)))

;; 未选中区域时，按 M-w / C-w 直接复制 / 剪切当前整行💡 进阶彩蛋：它还支持配合数字前
;; 缀！比如不选中文字时，你按 M-3 C-w，就会一口气剪切掉从当前行开始的连续 3 整行；按
;; M-3 M-w 就会一口气复制连续 3 整行！
(use-package whole-line-or-region
  :diminish whole-line-or-region-local-mode
  :hook (after-init . whole-line-or-region-global-mode))


;; 高亮字符串内部的转义字符（如 \n, \t, \f, \" 等）
(use-package highlight-escape-sequences
  :hook (after-init . hes-mode))


;; 按下前缀键（如 C-x / C-h / C-c）停顿时，自动弹出快捷键提示菜单
(use-package which-key
  :ensure nil  ; Emacs 30+ 已原生内置；若为 Emacs 29 及以前版本请改为 :ensure t
  :diminish
  :hook (after-init . which-key-mode)
  :custom
  ;; 按下前缀键后停顿多久弹出菜单（Purcell 用1.5 秒）
  (which-key-idle-delay 1.5))


;; 按代码语法层级逐级智能扩张 / 收缩选区（现代 Tree-sitter 增强版）
(use-package expreg
  :bind (("C-=" . expreg-expand)
         ("C--" . expreg-contract)))

(provide 'init-editing-utils)
;;; init-editing-utils.el ends here
