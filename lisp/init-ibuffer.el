;;; init-ibuffer.el --- ibuffer settings -*- lexical-binding: t; byte-compile-warnings: (not unresolved free-vars); -*-
;;; Commentary:
;;; Code:

(use-package ibuffer
  :ensure nil
  :bind ([remap list-buffers] . ibuffer-jump)  ; 自动接管 C-x C-b
  :custom
  (ibuffer-expert t)                      ; 批量删除未修改的 buffer 时不再啰嗦地问 yes/no
  (ibuffer-show-empty-filter-groups nil)
  (ibuffer-filter-group-name-face 'font-lock-doc-face)  ; [吸收自 Purcell] 分组标题高亮更清晰
  :config
  ;; [吸收自 Purcell] 人类可读的文件大小列（如 12k / 1.5M）
  ;; 注：Emacs 31+ 可删掉这段，直接用 :custom (ibuffer-human-readable-size t)
  (define-ibuffer-column size-h
    (:name "Size" :inline t)
    (file-size-human-readable (buffer-size)))
  )


(use-package ibuffer-project
  :after ibuffer
  :custom
  ;; [吸收自 Purcell 思路] 更合理的列宽 + 相对路径（按反引号 ` 可在两套格式间切换）
  (ibuffer-formats
   '((mark modified read-only locked " "
           (name 24 24 :left :elide)
           " "
           (size-h 9 -1 :right)
           " "
           (mode 16 16 :left :elide)
           " "
           project-file-relative)
     (mark modified read-only locked " "
           (name 24 24 :left :elide)
           " "
           (size-h 9 -1 :right)
           " "
           (mode 16 16 :left :elide)
           " "
           filename-and-process)))
  :config
  (defun hhb/ibuffer-project-setup ()
    (setq ibuffer-filter-groups (ibuffer-project-generate-filter-groups))
    (if (eq ibuffer-sorting-mode 'project-file-relative)
        (ibuffer-update nil t)
      (ibuffer-do-sort-by-project-file-relative)))

  (add-hook 'ibuffer-hook #'hhb/ibuffer-project-setup))

(provide 'init-ibuffer)
;;; init-ibuffer.el ends here
