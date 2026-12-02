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


;; ;; add by hhb: 将字体设置函数添加到 GUI 帧创建后的钩子中
;; (defun hhb/setup-gui-fonts ()
;;   "Set default English and CJK fonts for GUI frames safely."
;;   (let ((en-font-name "Ubuntu Mono")
;;         (en-font-size (if (eq system-type 'darwin) 25 20)))
;;     ;; 先检查系统中是否安装了 Ubuntu Mono 字体，安装了才设置，防止换电脑报错
;;     (when (find-font (font-spec :name en-font-name))
;;       (set-frame-font (format "%s-%d" en-font-name en-font-size) t t))))

;; add by hhb: 首个 GUI 窗口创建后设置默认与 CJK 字体，生效后自动卸载钩子
(defun hhb/setup-gui-fonts ()
  "Set default and CJK fonts for GUI frames once."
  (let* ((font "Maple Mono Normal NF CN")
         ;; macOS 用 23pt（浮点）；Linux 锁定 25px（整数，5 的倍数防止 24px 错位）
         (spec (font-spec :family font
                          :size (if (eq system-type 'darwin) 23.0 25))))
    (when (find-font spec)
      (set-face-attribute 'default nil :font spec)
      (set-face-attribute 'fixed-pitch nil :family font)
      (dolist (script '(han cjk-misc kana))
        (set-fontset-font t script (font-spec :family font)))
      (remove-hook 'after-make-window-system-frame-hooks #'hhb/setup-gui-fonts))))

(add-hook 'after-make-window-system-frame-hooks #'hhb/setup-gui-fonts)


;; ;; add by hhb: 等待窗口在当前屏幕落位后再全屏（兼容启动、C-x 5 2 与 emacsclient -c）
;; (defun hhb/schedule-fullscreen (&optional frame)
;;   "Delay fullscreen slightly so WM places FRAME on the current monitor first."
;;   (let ((target (or frame (selected-frame))))
;;     (when (and (display-graphic-p target)
;;                (not (frame-parent target))
;;                (not (eq (frame-parameter target 'minibuffer) 'only)))
;;       (run-at-time
;;        0.1 nil
;;        (lambda (f)
;;          (when (and (frame-live-p f)
;;                     (not (memq (frame-parameter f 'fullscreen)
;;                                '(fullboth fullscreen))))
;;            (with-selected-frame f
;;              (toggle-frame-fullscreen))))
;;        target))))

;; (add-hook 'window-setup-hook #'hhb/schedule-fullscreen)
;; (add-hook 'after-make-frame-functions #'hhb/schedule-fullscreen)

;; add by hhb: 等待窗口在当前屏幕落位后再全屏（兼容启动、C-x 5 2 与 emacsclient -c）
(defun hhb/schedule-fullscreen (&optional frame)
  "Delay fullscreen slightly so WM places FRAME on the current monitor first."
  (let ((target (or frame (selected-frame))))
    (when (and (display-graphic-p target)
               (not (frame-parent target))
               (not (eq (frame-parameter target 'minibuffer) 'only)))
      (run-at-time
       0.2 nil
       (lambda (f)
         (when (and (frame-live-p f)
                    (not (memq (frame-parameter f 'fullscreen)
                               '(fullboth fullscreen))))
           (with-selected-frame f
             (toggle-frame-fullscreen))))
       target))))

;; 100 确保排在 bufferlo 等启动末尾钩子（t/90）之后再开始延时，避免时间被同步加载吞掉
(add-hook 'window-setup-hook #'hhb/schedule-fullscreen 100)
(add-hook 'after-make-frame-functions #'hhb/schedule-fullscreen 100)

(provide 'init-frame-hooks)
;;; init-frame-hooks.el ends here
