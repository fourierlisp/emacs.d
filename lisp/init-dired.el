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


(use-package nerd-icons-dired
  :hook (dired-mode . nerd-icons-dired-mode))

;; M-x nerd-icons-install-fonts RET

(provide 'init-dired)
;;; init-dired.el ends here
