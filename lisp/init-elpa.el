;;; init-elpa.el --- Settings and helpers for package.el -*- lexical-binding: t -*-
;;; Commentary:
;;; Code:

(require 'package)

;; 不同版本的 Emacs 使用独立的插件目录，防止升级后字节码不兼容
(setq package-user-dir
      (locate-user-emacs-file
       (format "elpa-%s.%s" emacs-major-version emacs-minor-version)))

;; 添加 MELPA 源（gnu 和 nongnu 源在现代 Emacs 中已默认内置，无需重复添加）
(add-to-list 'package-archives
             '("melpa" . "https://melpa.org/packages/") t)

;; 允许安装未签名源（如 melpa）中的包
(add-to-list 'package-unsigned-archives "melpa")

;; 软件源优先级：优先使用官方稳定源，其次使用 MELPA 滚动源
(setq package-archive-priorities
      '(("gnu"    . 10)
        ("nongnu" . 8)
        ("melpa"  . 5)))

;; 安装插件时自动进行原生编译 (Native Compilation)
(setq package-native-compile t
      package-install-upgrade-built-in nil) ;;默认行为，让配置意图更清晰

;; 静默原生编译警告：只悄悄记录在后台，绝不主动弹窗打断你！
(setq native-comp-async-report-warnings-errors 'silent)

;; 初始化包管理器
(package-initialize)

;; 首次在新电脑/空目录启动时，自动拉取源清单，防止 use-package-always-ensure 找不到包而报错
(unless package-archive-contents
  (package-refresh-contents))

;; 初始化并配置内置的 use-package
(require 'use-package)
(setq use-package-always-ensure t)

;; 如果不处于调试模式，让 use-package 生成更精简的代码以加速启动
;; use-package-expand-minimally 的主要作用不只是减少生成代码的数量，它还会关闭部分展开阶段的错误捕获检查。
(setq use-package-expand-minimally (not init-file-debug))

(provide 'init-elpa)
;;; init-elpa.el ends here
