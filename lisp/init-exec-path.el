;;; init-exec-path.el --- Set up exec-path to help Emacs find programs -*- lexical-binding: t -*-
;;; Commentary:
;;; Code:

(use-package exec-path-from-shell
  ;; 仅在非 Windows 系统的图形界面（GUI）或守护进程（Daemon）模式下启用
  :if (and (not (memq system-type '(ms-dos windows-nt)))
           (or (display-graphic-p)
               (daemonp)))
  ;; 强制立即加载（即使全局设置了 use-package-always-defer t），
  ;; 确保后续插件（如 Magit、LSP 等）能立刻找到外部命令
  :demand t
  :config
  (dolist (var '("SSH_AUTH_SOCK"
                 "SSH_AGENT_PID"
                 "GPG_AGENT_INFO"
                 "LANG"
                 "LC_CTYPE"
                 "NIX_SSL_CERT_FILE"
                 "NIX_PATH"))
    (add-to-list 'exec-path-from-shell-variables var))
  (exec-path-from-shell-initialize))

(provide 'init-exec-path)
;;; init-exec-path.el ends here
