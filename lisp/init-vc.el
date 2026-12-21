;;; init-vc.el --- Version control support -*- lexical-binding: t -*-
;;; Commentary:

;; Most version control packages are configured separately: see
;; init-git.el, for example.

;;; Code:

(use-package diff-hl
  :functions (diff-hl-flydiff-mode
              global-diff-hl-show-hunk-mouse-mode)
  :hook
  (after-init . global-diff-hl-mode)
  (dired-mode . diff-hl-dired-mode-unless-remote)
  (magit-pre-refresh . diff-hl-magit-pre-refresh)
  (magit-post-refresh . diff-hl-magit-post-refresh)
  :config
  (diff-hl-flydiff-mode 1)
  (global-diff-hl-show-hunk-mouse-mode 1))

(provide 'init-vc)
;;; init-vc.el ends here
