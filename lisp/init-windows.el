;;; init-windows.el --- Buile-in minimalist window and workspace setup -*- lexical-binding: t; byte-compile-warnings:(not unresolved free-vars) -*-
;;; Commentary:
;;; Code:

;; 分屏布局撤销/重做
(use-package winner
  :ensure nil
  :hook (after-init . winner-mode))


;; 基础窗口行为：智能分屏、可逆最大化与等比例缩放
(use-package window
  :ensure nil
  :preface
  (defun my/split-window-with-other-buffer (split-fn &optional keep-focus)
    "使用 SPLIT-FN 分屏并在新窗口显示上一个 buffer。
默认切换光标到新窗口；若 KEEP-FOCUS 非 nil，则保持光标在原窗口。"
    (let ((target-window (funcall split-fn)))
      (set-window-buffer target-window (other-buffer))
      (unless keep-focus
        (select-window target-window))))

  (defun my/split-window-below-and-switch (&optional arg)
    "上下分屏，在新窗口打开上一个 buffer 并切过去（加 C-u 则保持光标不动）。"
    (interactive "P")
    (my/split-window-with-other-buffer #'split-window-below arg))

  (defun my/split-window-right-and-switch (&optional arg)
    "左右分屏，在新窗口打开上一个 buffer 并切过去（加 C-u 则保持光标不动）。"
    (interactive "P")
    (my/split-window-with-other-buffer #'split-window-right arg))

  (defun my/toggle-delete-other-windows ()
    "在“最大化当前窗口”与“恢复之前的分屏布局”之间切换。"
    (interactive)
    (if (and (bound-and-true-p winner-mode)
             (one-window-p 'nomini))
        (winner-undo)
      (delete-other-windows)))

  :bind (("C-x 2" . my/split-window-below-and-switch)
         ("C-x 3" . my/split-window-right-and-switch)
         ("C-x 1" . my/toggle-delete-other-windows))
  :custom
  ;; 多窗口拆分/关闭时，按比例调整其余窗口大小
  (window-combination-resize t))


;; 切换窗口或大跨度跳转时，脉冲高亮当前行
(use-package pulsar
  :hook (after-init . pulsar-global-mode)
  :custom
  (pulsar-pulse-region-functions nil)
  (pulsar-resolve-pulse-function-aliases t)
  :config
  ;; 让自定义的分屏与最大化切换也触发光标行闪烁提示
  (dolist (fn '(my/split-window-below-and-switch
                my/split-window-right-and-switch
                my/toggle-delete-other-windows))
    (add-to-list 'pulsar-pulse-functions fn)))

(provide 'init-windows)
;;; init-windows.el ends here
