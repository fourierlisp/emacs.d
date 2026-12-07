;;; init-osx-keys.el --- Configure keys specific to macOS -*- lexical-binding: t -*-
;;; Commentary:
;;; Code:

(when (eq system-type 'darwin)
  (setq mac-command-modifier 'meta
        mac-option-modifier 'none)
  ;; 禁用横向滚轮事件，防止触控板斜滑误触报错
  (dolist (multiple '("" "double-" "triple-"))
    (dolist (direction '("right" "left"))
      (keymap-global-set (format "<%swheel-%s>" multiple direction) #'ignore))))

(provide 'init-osx-keys)
;;; init-osx-keys.el ends here
