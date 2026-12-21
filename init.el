;;; init.el --- Load the full configuration -*- lexical-binding: t -*-
;;; Commentary:

;; This file bootstraps the configuration, which is divided into
;; a number of other files.

;;; Code:

(let ((minver "28.1"))
  (when (version< emacs-version minver)
    (error "Your Emacs is too old -- this config requires v%s or higher" minver)))
(when (version< emacs-version "30.1")
  (message "Your Emacs is old, and some functionality in this config will be disabled. Please upgrade if possible."))

(defconst *is-a-mac* (eq system-type 'darwin))

;; Process performance tuning
(setq read-process-output-max (* 4 1024 1024))
(setq process-adaptive-read-buffering nil)

;; Defer fontification while input is pending.
(setq jit-lock-defer-time 0)

;; 1. 将 lisp/ 目录加入加载路径
(add-to-list 'load-path (expand-file-name "lisp" user-emacs-directory))

;; 2. 开启内置性能统计（可选）
(setq use-package-compute-statistics t)

;; 3. 【提早指定】防止后续包管理器初始化时污染 init.el
(setq custom-file (locate-user-emacs-file "custom.el"))

;; 4. 初始化包管理器与 use-package 基础设置
(require 'init-elpa)  ;; Machinery for installing required packages
(require 'init-exec-path)

(use-package diminish
  )

;; 5. 按顺序加载你的功能模块
(require 'init-gcmh)

(require 'init-frame-hooks)
(require 'init-themes)
(require 'init-osx-keys)
(require 'init-gui-frames)
(require 'init-completion)

(require 'init-locales)

(require 'init-editing-utils)
(require 'init-whitespace)
(require 'init-windows)

(require 'init-sessions)
(require 'init-project)
(require 'init-ibuffer)
(require 'init-workspaces)

(require 'init-dired)
(require 'init-isearch)

(require 'init-org)
(require 'init-org-blog)

(require 'init-vc)
(require 'init-git)

(require 'init-eglot)
(require 'init-flymake)
(require 'init-misc)
(require 'init-lisp)

(require 'init-treesitter)

;; 6. 【最后加载】让 custom.el 中的设置生效
;; （如果你希望手写代码的优先级永远高于 custom.el，也可以把下面两行移到第 2 步下面）
(when (file-exists-p custom-file)
  (load custom-file))

(provide 'init)

;; Local Variables:
;; coding: utf-8
;; no-byte-compile: t
;; End:
;;; init.el ends here
