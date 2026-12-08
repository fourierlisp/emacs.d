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

(provide 'init-locales)
;;; init-locales.el ends here
