;;; init-gui-frames.el -- Behaviour specific to non-TTY frames -*- lexical-binding: t -*-
;;; Commentary:
;;; Code:

;; Suppress GUI features
(setq use-file-dialog nil)
(setq use-dialog-box nil)
(setq inhibit-startup-screen t)
(setq ring-bell-function 'ignore) 

;; Window & frame pixelwise resizing
(setq window-resize-pixelwise t
      frame-resize-pixelwise t)

(when (fboundp 'tool-bar-mode)
  (tool-bar-mode -1))
(when (fboundp 'set-scroll-bar-mode)
  (set-scroll-bar-mode nil))

(menu-bar-mode -1)

;; 把Emacs图形窗口（Frame）四周的内边距设为0像素，让编辑区紧贴窗口边缘
(let ((no-border '(internal-border-width . 0)))
  (add-to-list 'default-frame-alist no-border)  ; 管未来的窗口
  (add-to-list 'initial-frame-alist no-border)) ; 管"首启动帧"
(set-frame-parameter nil 'internal-border-width 0) ; 管眼前正开着的窗口

;; frame-title
(setq frame-title-format
      '((:eval (if (buffer-file-name)
                   (abbreviate-file-name (buffer-file-name))
                 "%b"))))

;; Enable precise pixel scrolling(Emacs 29+)
(when (fboundp 'pixel-scroll-precision-mode)
  (pixel-scroll-precision-mode 1))

(provide 'init-gui-frames)
;;; init-gui-frames.el ends here
