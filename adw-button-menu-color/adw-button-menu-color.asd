;;;
(asdf:defsystem #:adw-button-menu-color
  :description "Simple adwaita color selection"
  :author "Jacek Podkanski"
  :depends-on (#:cl-gtk4.adw)

  :components ((:module "src"
                :serial t
                :components ((:file "package")
                             (:file "adw-button-menu-color")))))
