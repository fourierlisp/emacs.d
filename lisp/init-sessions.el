;;; init-sessions.el --- Built-in minimalist session persistence -*- lexical-binding: t -*-
;;; Commentary:
;; Session persistence using built-in packages: savehist,saveplace, and recentf.
;;; Code:

;; 历史记录持久化(命令历史、搜索历史等)
(use-package savehist
  :ensure nil
  :hook (after-init . savehist-mode)
  :custom
  (history-length 1000)
  (history-delete-duplicates t)
  (savehist-additional-variables '(search-ring regexp-search-ring)))

;; 自动记住每个文件的光标位置
(use-package saveplace
  :ensure nil
  :hook (after-init . save-place-mode))


;; 最近关闭的文件列表（打开/保存/bufferlo 恢复均不置顶，仅在关闭 buffer 时置顶）
(use-package recentf
  :ensure nil
  :hook (after-init . recentf-mode)
  :bind ("C-x C-r" . recentf-open)
  :custom
  (recentf-max-saved-items 300)
  (recentf-auto-cleanup 'never) ; 禁止自动清理，避免切分支或临时路径缺失导致记录被删
  (recentf-exclude
   `(,#'file-remote-p
     ,#'my/recentf-exclude-p
     "^/tmp/"
     "^/private/tmp/"
     ,(concat "^" (regexp-quote temporary-file-directory))
     "COMMIT_EDITMSG\\'"))
  :config
  (defvar my/recentf-dirty-p nil
    "自上次落盘以来 `recentf-list' 是否有变更。")
  (defvar my/recentf-autosave-timer nil
    "Emacs 30 及以下版本的定期空闲保存定时器。")
  (defvar my/recentf-save-timer nil
    "关闭文件后的防抖保存定时器。")
  (defvar-local my/visited-file-buffer-p nil
    "标记该 buffer 是否被用户真实访问过（用于排除 consult 临时预览与内部临时 buffer）。")

  ;; 动态排除规则：排除书签/状态文件、no-littering 目录及 Emacs 内部缓存（保留 init.el 等个人配置）
  (defun my/recentf-exclude-p (file)
    (let* ((expanded (expand-file-name file))
           (emacs-dirs
            (delete-dups
             (delq nil
                   (list
                    (file-name-as-directory (expand-file-name user-emacs-directory))
                    (ignore-errors
                      (file-name-as-directory (file-truename user-emacs-directory))))))))
      (or
       ;; 1. 显式排除 bookmark / recentf / savehist 等内部状态文件
       (seq-some
        (lambda (sym)
          (and (boundp sym)
               (stringp (symbol-value sym))
               (string= expanded (expand-file-name (symbol-value sym)))))
        '(bookmark-default-file recentf-save-file savehist-file))
       ;; 2. 兼容 no-littering 自定义 var / etc 目录
       (seq-some
        (lambda (sym)
          (and (boundp sym)
               (stringp (symbol-value sym))
               (string-prefix-p
                (file-name-as-directory (expand-file-name (symbol-value sym)))
                expanded)))
        '(no-littering-var-directory no-littering-etc-directory))
       ;; 3. 排除 user-emacs-directory 下的内部目录与常见状态文件（兼容软链接）
       (seq-some
        (lambda (dir)
          (and (string-prefix-p dir expanded)
               (string-match-p
                "\\`\\(?:\\(?:recentf\\|bookmarks\\|savehist\\)\\(?:\\.el\\)?\\'\\|\\(?:elpa\\|eln-cache\\|var\\|etc\\)/\\)"
                (substring expanded (length dir)))))
        emacs-dirs))))

  ;; 追踪列表变更与落盘状态，避免无变更时重复写盘
  (defun my/recentf-mark-dirty (&rest _)
    (setq my/recentf-dirty-p t))

  (defun my/recentf-mark-clean (&rest _)
    (setq my/recentf-dirty-p nil))

  (advice-add 'recentf-push :after #'my/recentf-mark-dirty)
  (advice-add 'recentf-save-list :after #'my/recentf-mark-clean)

  ;; 彻底静默保存（仅在列表有变更时写盘，且不刷屏 echo area 与 *Messages*）
  (defun my/recentf-save-silently ()
    (when (and (bound-and-true-p recentf-mode)
               my/recentf-dirty-p)
      (let ((inhibit-message t)
            (message-log-max nil)
            (save-silently t))
        (recentf-save-list))))

  ;; 1. 定期静默保存（适配 Emacs 30 与 Emacs 31+）
  (if (boundp 'recentf-autosave-interval)
      (setopt recentf-show-messages nil
              recentf-autosave-interval 120)
    (when (timerp my/recentf-autosave-timer)
      (cancel-timer my/recentf-autosave-timer))
    (setq my/recentf-autosave-timer
          (run-with-idle-timer 120 t #'my/recentf-save-silently)))

  ;; 2. 防抖保存：关闭 buffer 后空闲 2 秒静默落盘
  (defun my/recentf-save-debounced ()
    (when (timerp my/recentf-save-timer)
      (cancel-timer my/recentf-save-timer))
    (setq my/recentf-save-timer
          (run-with-idle-timer 2 nil #'my/recentf-save-silently)))

  ;; 3. 将文件置顶（跳过远程文件、已置顶文件及排除规则）
  (defun my/recentf-promote-file (file)
    (when (and (bound-and-true-p recentf-mode)
               file
               (not (file-remote-p file)))
      (let ((expanded (recentf-expand-file-name file)))
        (when (and (not (equal (car recentf-list) expanded))
                   (recentf-include-p expanded))
          (recentf-push expanded)))))

  ;; 4. recentf-mode 启用后：
  ;;    (a) 摘掉原生“打开/保存即置顶”钩子（彻底切断 bookmark-write-file 等写入污染）
  ;;    (b) 纯内存清除历史文件中残留的排除项（不检查磁盘存在性）
  (defun my/recentf-on-mode-enable ()
    (when recentf-mode
      (remove-hook 'find-file-hook #'recentf-track-opened-file)
      (remove-hook 'write-file-functions #'recentf-track-opened-file)
      (when recentf-list
        (let ((filtered (seq-filter #'recentf-include-p recentf-list)))
          (unless (= (length filtered) (length recentf-list))
            (setq recentf-list filtered
                  my/recentf-dirty-p t)
            (my/recentf-save-debounced))))))

  (add-hook 'recentf-mode-hook #'my/recentf-on-mode-enable)
  (my/recentf-on-mode-enable)

  ;; 5. 打开、bufferlo 恢复或切入文件时：只打“真实访问过”的标记，绝不置顶
  (defun my/recentf-mark-visited ()
    (when (and buffer-file-name
               (not (active-minibuffer-window)))
      (setq my/visited-file-buffer-p t)))

  (defun my/recentf-mark-window-visited (&optional _)
    (unless (active-minibuffer-window)
      (let* ((win (selected-window))
             (buf (and (window-live-p win) (window-buffer win))))
        (when (buffer-live-p buf)
          (with-current-buffer buf
            (when buffer-file-name
              (setq my/visited-file-buffer-p t)))))))

  ;; 6. 仅在真实访问过的文件 buffer 被关闭时置顶，并 2 秒防抖落盘
  (defun my/recentf-on-kill-buffer ()
    (when (and (bound-and-true-p recentf-mode)
               my/visited-file-buffer-p
               buffer-file-name)
      (my/recentf-promote-file buffer-file-name)
      (when my/recentf-dirty-p
        (my/recentf-save-debounced))))

  (add-hook 'find-file-hook #'my/recentf-mark-visited)
  (add-hook 'window-selection-change-functions #'my/recentf-mark-window-visited)
  (add-hook 'window-buffer-change-functions #'my/recentf-mark-window-visited)
  (add-hook 'kill-buffer-hook #'my/recentf-on-kill-buffer))

(provide 'init-sessions)
;;; init-sessions.el ends here
