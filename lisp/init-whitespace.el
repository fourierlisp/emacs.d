;;; init-whitespace.el --- Built-in whitespace handing -*- lexical-binding: t -*-
;;; Commentary:
;;; Code:

(defun hhb/enable-whitespace-hygiene ()
  "Show trailing whitespace and run `whitespace-cleanup' before saving."
  (unless (derived-mode-p 'markdown-mode 'diff-mode)
    (setq-local show-trailing-whitespace t)
    (add-hook 'before-save-hook #'whitespace-cleanup nil t)))

(dolist (hook '(prog-mode-hook conf-mode-hook text-mode-hook))
  (add-hook hook #'hhb/enable-whitespace-hygiene))

;; 逃生开关：偶尔需要修改别人很脏的老代码时，执行一次 M-x 临时关掉当前文件的自动清理
(defun hhb/disable-whitespace-cleanup-here ()
  "Disable automatic whitespace cleanup in the current buffer."
  (interactive)
  (remove-hook 'before-save-hook #'whitespace-cleanup t)
  (message "已关闭当前 Buffer 的保存自动清理空白"))

(provide 'init-whitespace)
;;; init-whitespace.el ends here
