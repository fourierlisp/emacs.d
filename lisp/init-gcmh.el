;;; init-gcmh.el --- Settings and helpers for package.el -*- lexical-binding: t -*-
;;; Commentary:
;;; Code:

  (use-package gcmh
    :demand t

    :init
    ;; GC threshold during normal Emacs usage.
    (setq gcmh-high-cons-threshold (* 128 1024 1024))

    :diminish gcmh-mode

    :config
    ;; Enable GCMH globally.
    (gcmh-mode 1))

(provide 'init-gcmh)
;;; init-gcmh.el ends here
