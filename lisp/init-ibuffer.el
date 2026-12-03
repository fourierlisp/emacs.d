;;; init-ibuffer.el --- ibuffer settings -*- lexical-binding: t -*-
;;; Commentary:
;;; Code:

(use-package ibuffer
  :ensure nil
  :bind ([remap list-buffers] . ibuffer-jump)  ; 自动接管 C-x C-b
  :custom
  (ibuffer-expert t)                      ; 批量删除未修改的 buffer 时不再啰嗦地问 yes/no
  (ibuffer-show-empty-filter-groups nil)
  :config
  (keymap-set ibuffer-mode-map "TAB" #'ibuffer-toggle-filter-group))


(use-package ibuffer-project
  :after ibuffer
  :custom
  (ibuffer-project-use-cache t)          ; 缓存目录->项目映射，加快打开速度
  :config
  (defun my/ibuffer-project-setup ()
    (setq ibuffer-filter-groups (ibuffer-project-generate-filter-groups))
    (if (eq ibuffer-sorting-mode 'project-file-relative)
        (ibuffer-update nil t)           ; 已有排序模式时主动重绘，确保新项目立即归组
      (ibuffer-do-sort-by-project-file-relative)))

  (add-hook 'ibuffer-hook #'my/ibuffer-project-setup))


(provide'init-ibuffer)
;;; init-ibuffer.el ends here
