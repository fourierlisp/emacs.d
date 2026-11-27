;;; init-frame-hooks.el --- Provide specific hooks for GUI/TTY frame creation -*- lexical-binding: t -*-
;;; Commentary:
;;; Code:

(defvar after-make-console-frame-hooks '()
  "Hooks to run after creating a new TTY frame")
(defvar after-make-window-system-frame-hooks '()
  "Hooks to run after creating a new window-system frame")

(defun run-after-make-frame-hooks (frame)
  "Run configured hooks in response to the newly-created FRAME.
Selectively runs either `after-make-console-frame-hooks' or
`after-make-window-system-frame-hooks'"
  (with-selected-frame frame
    (run-hooks (if window-system
                   'after-make-window-system-frame-hooks
                 'after-make-console-frame-hooks))))

(add-hook 'after-make-frame-functions 'run-after-make-frame-hooks)

(defconst sanityinc/initial-frame (selected-frame)
  "The frame (if any) active during Emacs initialization.")

(add-hook 'after-init-hook
          (lambda () (when sanityinc/initial-frame
                  (run-after-make-frame-hooks sanityinc/initial-frame))))



;; =============================================================================
;; add by hhb: 将字体设置函数添加到 GUI 帧创建后的钩子中
;; =============================================================================
(defun hhb/setup-gui-fonts ()
  "Set default English and CJK fonts for GUI frames safely."
  (let ((en-font-name "Ubuntu Mono")
        (en-font-size (if (eq system-type 'darwin) 25 20)))
    ;; 先检查系统中是否安装了 Ubuntu Mono 字体，安装了才设置，防止换电脑报错
    (when (find-font (font-spec :name en-font-name))
      (set-frame-font (format "%s-%d" en-font-name en-font-size) t t))))

;; 真正挂载到本文件定义的 GUI 钩子上
(add-hook 'after-make-window-system-frame-hooks #'hhb/setup-gui-fonts)


;; ;; add by hhb:  Set default font for GUI frames. 
;; (let ((font (if *is-a-mac*
;;                 "Ubuntu Mono-25"
;;               "Ubuntu Mono-20")))

;;   ;; Apply to the initial frame.
;;   (add-to-list 'initial-frame-alist
;;                (cons 'font font))

;;   ;; Apply to all newly created frames.
;;   (add-to-list 'default-frame-alist
;;                (cons 'font font)))


(provide 'init-frame-hooks)
;;; init-frame-hooks.el ends here
