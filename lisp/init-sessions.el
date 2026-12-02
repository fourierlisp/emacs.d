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

;; 最近打开的文件列表（C-x C-r 快速打开，排除远程与临时文件）
(use-package recentf
  :ensure nil
  :hook ((after-init . recentf-mode)
         (kill-emacs . recentf-cleanup))
  :bind ("C-x C-r" . recentf-open)
  :custom
  (recentf-max-saved-items 300)
  (recentf-auto-cleanup 300) ; 空闲 300 秒自动清理，避免阻塞启动与退出
  (recentf-exclude
   `(,#'file-remote-p
     "^/tmp/"
     ,(concat "^" (regexp-quote temporary-file-directory))
     "COMMIT_EDITMSG\\'")))

(provide 'init-sessions)
;;; init-sessions.el ends here
