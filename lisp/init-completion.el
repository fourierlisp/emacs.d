;;; init-completion.el --- Config for completion  -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:

(use-package emacs
  :ensure nil
  :custom
  (tab-always-indent 'complete)
  (completion-cycle-threshold 4)
  ;; Emacs 30+: 防止 text-mode/org-mode 下 corfu-auto 触发 ispell 导致卡顿或报错
  (text-mode-ispell-word-completion nil))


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
  :preface
  (declare-function consult-ripgrep "consult")

  (defun sanityinc/consult-ripgrep-at-point (&optional dir initial)
  (interactive (list current-prefix-arg
                     (if (use-region-p)
                         (buffer-substring-no-properties
                          (region-beginning) (region-end))
                       (if-let* ((s (symbol-at-point)))
                           (symbol-name s)))))
  (consult-ripgrep dir initial))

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
   ("r" . consult-ripgrep)
   ("R" . sanityinc/consult-ripgrep-at-point)
   ("d" . consult-find)
   ;; 原生 C-s 过程中一键带词无缝切入 consult-line / 选历史词
   :map isearch-mode-map
   ("M-s l" . consult-line)
   ("M-e" . consult-isearch-history))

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
   consult-source-file-register
   sanityinc/consult-ripgrep-at-point
   :preview-key "M-P"))


(use-package embark-consult
  :defer t)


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

  :bind (:map corfu-map
              ("M-RET" . hhb/corfu-quit-and-newline))

  :config
  ;; Show candidate documentation popup.
  (corfu-popupinfo-mode 1)
  (corfu-history-mode 1)
  (with-eval-after-load 'savehist
    (add-to-list 'savehist-additional-variables 'corfu-history)))


(use-package hippie-exp
  :ensure nil
  :bind ([remap dabbrev-expand] . hippie-expand)
  :custom
  (hippie-expand-try-functions-list
   '(try-complete-file-name-partially
     try-complete-file-name
     try-expand-dabbrev
     try-expand-dabbrev-all-buffers
     try-expand-dabbrev-from-kill)))

(provide 'init-completion)
;;; init-completion.el ends here
