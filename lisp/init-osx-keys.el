;;; init-osx-keys.el --- Configure keys specific to macOS -*- lexical-binding: t -*-
;;; Commentary:
;;; Code:

(when (eq system-type 'darwin)
  (setq mac-command-modifier 'meta
        mac-option-modifier 'none)

  ;; 禁用横向滚轮事件，防止触控板斜滑误触报错
  (dolist (multiple '("" "double-" "triple-"))
    (dolist (direction '("right" "left"))
      (keymap-global-set (format "<%swheel-%s>" multiple direction) #'ignore)))

  ;; 恢复常用的 macOS 原生窗口快捷键
  (keymap-global-set "M-`" 'ns-next-frame)
  (keymap-global-set "M-h" 'ns-do-hide-emacs)
  (with-eval-after-load 'nxml-mode
    (keymap-unset nxml-mode-map "M-h" t)))

(provide 'init-osx-keys)
;;; init-osx-keys.el ends here
