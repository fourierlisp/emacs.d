;;; init-gcmh.el --- Settings and helpers for package.el -*- lexical-binding: t -*-
;;; Commentary:
;;; Code:

(use-package gcmh
  :diminish gcmh-mode
  :init
  ;; GC threshold during normal Emacs usage.
  (setq gcmh-high-cons-threshold (* 128 1024 1024))
  :hook (after-init . gcmh-mode))

(provide 'init-gcmh)
;;; init-gcmh.el ends here
