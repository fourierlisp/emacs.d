;;; init-flymake.el --- Configure Flymake global behaviour -*- lexical-binding: t -*-
;;; Commentary:
;;; Code:

(use-package flymake
  :ensure nil
  :hook (prog-mode . flymake-mode)
  :bind (:map flymake-mode-map
              ("C-c ! l" . flymake-show-buffer-diagnostics)
              ("C-c ! L" . flymake-show-project-diagnostics)
              ("C-c ! n" . flymake-goto-next-error)
              ("C-c ! p" . flymake-goto-prev-error)
              ("C-c ! c" . flymake-start))
  ;; Emacs 30+ 可选：在行尾显示诊断信息（可选值：nil / 'short / t）
  ;; :custom
  ;; (flymake-show-diagnostics-at-end-of-line t)
  )

(provide 'init-flymake)
;;; init-flymake.el ends here
