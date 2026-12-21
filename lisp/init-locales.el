;;; init-locales.el --- Configure default locale -*- lexical-binding: t; byte-compile-warnings:(not unresolved free-vars)-*-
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
;; 跨平台 sis 纯净源头配置 (Debian 13 & macOS NS 版 Emacs 通用)
;; 100% 使用底层 C 原语 call-process，彻底绕过 shell-command-to-string：
;;   - 零 push-mark 调用 -> 绝不污染 global-mark-ring
;;   - 不起 /bin/sh 子 shell -> 响应更快、笔记本更省电
;;   - 无需给 Emacs 核心函数打任何 advice 补丁
;; ============================================================
(defun my/sis-get-output (program &rest args)
  "同步调用 PROGRAM（传入 ARGS） 读取 stdout 并去空白，丢弃 stderr，兼容 TRAMP."
  (let ((default-directory (expand-file-name "~")))
    (with-temp-buffer
      (if (eql 0 (apply #'call-process program nil '(t nil) nil args))
          (string-trim (buffer-string))
        ""))))

(defun my/sis-run-cmd (program &rest args)
  "同步调用 PROGRAM（传入 ARGS）切换输入法，丢弃所有输出，兼容 TRAMP."
  (let ((default-directory (expand-file-name "~")))
    (apply #'call-process program nil nil nil args)))

(defun my/sis-focus-in-english ()
  "焦点回到 Emacs 时，自动切为英文输入法."
  (when (eq (frame-focus-state) t)
    (sis-set-english)))

(use-package sis
  :config
  (let ((sis-ready nil))
    (cond
     ;; --- Debian 13 (Linux) ---
     ((eq system-type 'gnu/linux)
      (if-let* ((bin (or (executable-find "fcitx5-remote")
                         (executable-find "fcitx-remote"))))
          (setq sis-external-ism bin
                sis-english-source "1"
                sis-other-source "2"
                sis-do-get (lambda () (my/sis-get-output sis-external-ism))
                sis-do-set (lambda (source)
                             (my/sis-run-cmd sis-external-ism
                                             (if (equal source sis-english-source) "-c" "-o")))
                sis-ready t)
        (when-let* ((bin (executable-find "ibus")))
          ;; 若用 ibus，将 "rime" 替换为 `ibus engine` 查到的五笔引擎名
          (setq sis-external-ism bin
                sis-english-source "xkb:us::eng"
                sis-other-source "rime"
                sis-do-get (lambda () (my/sis-get-output sis-external-ism "engine"))
                sis-do-set (lambda (source)
                             (my/sis-run-cmd sis-external-ism "engine" source))
                sis-ready t))))

     ;; --- macOS (NS 版 Emacs，通过 macism) ---
     ((eq system-type 'darwin)
      (when-let* ((bin (executable-find "macism")))
        ;; 替换为终端运行 `macism` 查到的【英文ID】和【五笔ID】
        (setq sis-external-ism bin
              sis-english-source "com.apple.keylayout.ABC"
              sis-other-source "com.apple.inputmethod.SCIM.WBX"
              sis-do-get (lambda () (my/sis-get-output sis-external-ism))
              sis-do-set (lambda (source)
                           (my/sis-run-cmd sis-external-ism source))
              sis-ready t))))

    (when sis-ready
      ;; 1. 光标变色提醒：英文时恢复默认（防误触神器） abcd
      ;; (setq sis-default-cursor-color "#ebd8b7")
      (setq sis-default-cursor-color "#de935f")
      (setq sis-other-cursor-color "red")   ;; 中文时的光标颜色
      (sis-global-cursor-color-mode t)

      ;; 2. 尊重模式（核心）：切回 Emacs、按 C-x/C-c、进 minibuffer、回 Evil Normal 模式自动切英文
      ;; 扩展需要拦截的前缀键名单（必须在 sis-global-respect-mode 之前设置）
      (setq sis-prefix-override-keys
            '("C-c" "C-x" "C-h" "M-s" "M-g"))
      (sis-global-respect-mode t)

      ;; 3. 放宽定时轮询间隔，更省电（默认 0.2s）
      (setq sis-auto-refresh-seconds 1)

      ;; 4. 开启行内中英混打模式abce
      (sis-global-inline-mode t)
      ;; 允许在英文状态下，连按【2 次空格】临时进入中文输入区：
      (setq sis-inline-with-other t)
      ;; 当 emacs 获取焦点后,自动设成英文输入法
      (add-function :after after-focus-change-function
                    #'my/sis-focus-in-english)
      )))

(provide 'init-locales)
;;; init-locales.el ends here
