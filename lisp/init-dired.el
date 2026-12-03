;;; init-dired.el --- Dired customisations -*- lexical-binding: t -*-
;;; Commentary:
;;; Code:

(use-package dired
  :ensure nil
  :custom
  (dired-dwim-target t)
  (dired-recursive-deletes 'top)
  (dired-kill-when-opening-new-dired-buffer t) ; 进出目录不残留一堆旧目录 buffer
  (dired-auto-revert-buffer t)                 ; 切回目录自动刷新
  (dired-listing-switches "-alh")              ; 文件大小显示 KB/MB
  :config
  (require 'dired-x)
  (when-let* ((gls (executable-find "gls")))
    (setq insert-directory-program gls
          dired-listing-switches "-alh --group-directories-first")))

(use-package diredfl
  :hook (dired-mode . diredfl-mode))

;; (use-package diff-hl
;;   :hook
;;   (prog-mode . diff-hl-mode)
;;   (dired-mode . diff-hl-dired-mode))

;; 建议：若以后整理出 init-vc.el / init-git.el，把这一整块移过去最合理
(use-package diff-hl
  :hook
  ((prog-mode text-mode conf-mode) . diff-hl-mode) ; 覆盖代码、笔记和配置文件
  (dired-mode . diff-hl-dired-mode)
  (magit-pre-refresh . diff-hl-magit-pre-refresh)  ; Magit 提交后自动刷新高亮
  (magit-post-refresh . diff-hl-magit-post-refresh))

(use-package nerd-icons-dired
  :hook (dired-mode . nerd-icons-dired-mode))

;; M-x nerd-icons-install-fonts RET

(provide 'init-dired)
;;; init-dired.el ends here


