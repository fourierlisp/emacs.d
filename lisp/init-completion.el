;;; init-completion.el --- Config for completion  -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:

(use-package emacs
  :ensure nil
  :custom
  (tab-always-indent 'complete)
  (completion-cycle-threshold 4))


(use-package vertico
  :hook (after-init . vertico-mode))


(use-package marginalia
  :hook (after-init . marginalia-mode))


(use-package orderless
  ;; Ensure loading even if `use-package-always-defer' is enabled
  :demand t
  :custom
  ;; Affects both minibuffer (Vertico/Consult) and in-buffer (Corfu).
  (completion-styles '(orderless basic))
  (completion-category-defaults nil)
  ;; Aligns with Purcell's defaults
  (completion-category-overrides nil))


;; (use-package embark-consult
;;   :after (embark consult)
;;   ;; Ensure loading once both `embark' and `consult' are loaded,
;;   ;; even if `:hook' or `use-package-always-defer' is used. 
;;   :demand t)


;; 仅在全新环境首次安装 embark-consult 时，临时屏蔽编译期触发的误报警告
(let* ((first-install (not (package-installed-p 'embark-consult)))
       (warning-suppress-types
        (if first-install
            (cons '(emacs) warning-suppress-types)
          warning-suppress-types))
       (warning-suppress-log-types
        (if first-install
            (cons '(emacs) warning-suppress-log-types)
          warning-suppress-log-types)))
  (use-package embark-consult
    :ensure t
    :hook
    (embark-collect-mode . consult-preview-at-point-mode))
  ;; 补一次加载：确保全新安装后的第一次启动（无需重启）就能立刻生效
  (when first-install
    (require 'embark-consult nil 'noerror)))

;; (use-package embark-consult
;;   :hook
;;   (embark-collect-mode . consult-preview-at-point-mode))


(use-package embark
  :after vertico
  :bind (:map vertico-map
	      ("C-c C-o" . embark-export)
	      ("C-c C-c" . embark-act)
	      ("C-c C-l" . embark-collect))
  ;; :config
  ;; ;; Compatibility with whole-line-or-region:
  ;; ;; https://github.com/purcell/whole-line-or-region/issues/30#issuecomment-3388095018
  ;; (push 'embark--mark-target
  ;;       (alist-get 'whole-line-or-region-delete-region
  ;;                  embark-around-action-hooks))
  )


(use-package consult

  :init
  ;; Use Consult to display Xref references and definitions.
  (setq xref-show-xrefs-function #'consult-xref
        xref-show-definitions-function #'consult-xref)

  :bind
  (([remap switch-to-buffer] . consult-buffer)
   ([remap switch-to-buffer-other-window] . consult-buffer-other-window)
   ([remap switch-to-buffer-other-frame]  . consult-buffer-other-frame)
   ([remap goto-line] . consult-goto-line)
   ;; M-s bindings in `search-map
   :map search-map
   ("l" . consult-line)
   ("r" . consult-ripgrep))

  :config
  ;; Disable automatic previews for expensive or noisy sources;
  ;; press M-P manually.
  (consult-customize
   consult-ripgrep
   consult-git-grep
   consult-grep
   consult-bookmark
   consult-recent-file
   consult-xref
   consult-source-recent-file
   consult-source-project-recent-file
   consult-source-bookmark
;;   sanityinc/consult-ripgrep-at-point  
   :preview-key "M-P"))


(use-package corfu
  :preface
  (defun sanityinc/corfu-disable-auto-in-eshell ()
    "Disable automatic popup completion in EShell."
    (setq-local corfu-auto nil))
  
  (defun hhb/corfu-quit-and-newline ()
    "Quit Corfu completion and insert a newline."
    (interactive)
    (corfu-quit)
    (newline-and-indent))
  :custom
  (corfu-auto t)
  (corfu-quit-no-match 'separator)

  :hook
  (after-init . global-corfu-mode)
  (eshell-mode . sanityinc/corfu-disable-auto-in-eshell)

  :bind
  (:map corfu-map
	("M-RET" . hhb/corfu-quit-and-newline))
  :config
  ;; Show candidate documentation popup.
  (corfu-popupinfo-mode 1))
  

(provide 'init-completion)
;;; init-completion.el ends here


;; ;; ----------------------------------------------------------------
;; ;; Consult
;; ;; ----------------------------------------------------------------

;; (use-package consult
;;   :ensure t
;;   :preface
;;   ;; Search using the active region or symbol at point.
;;   (defun sanityinc/consult-ripgrep-at-point (&optional dir initial)
;;     "Search with `consult-ripgrep', using region or symbol at point."
;;     (interactive
;;      (list current-prefix-arg
;;            (if (use-region-p)
;;                (buffer-substring-no-properties
;;                 (region-beginning) (region-end))
;;              (when-let* ((s (symbol-at-point)))
;;                (symbol-name s)))))
;;     (consult-ripgrep dir initial))

;;   :init
;;   ;; Use Consult to display Xref references.
;;   (setq xref-show-xrefs-function #'consult-xref)

;;   ;; Bind M-? only when ripgrep is available.
;;   (when (executable-find "rg")
;;     (keymap-global-set "M-?" #'sanityinc/consult-ripgrep-at-point))

;;   :bind
;;   (([remap switch-to-buffer] . consult-buffer)
;;    ([remap switch-to-buffer-other-window] . consult-buffer-other-window)
;;    ([remap switch-to-buffer-other-frame] . consult-buffer-other-frame)
;;    ([remap goto-line] . consult-goto-line))

;;   :config
;;   ;; Disable live preview for expensive or noisy sources; press M-P manually.
;;   (consult-customize
;;    consult-ripgrep
;;    consult-git-grep
;;    consult-grep
;;    consult-bookmark
;;    consult-recent-file
;;    consult-xref
;;    consult-source-recent-file
;;    consult-source-project-recent-file
;;    consult-source-bookmark
;;    sanityinc/consult-ripgrep-at-point
;;    :preview-key "M-P"))

