(asdf:defsystem #:adw-breakpoint-greeter
  :description "Simple adwaita greeter with breakpoint"
  :author "Jacek Podkanski"
  :depends-on (#:cl-gtk4.adw)

  :components ((:module "src"
                :serial t
                :components ((:file "package")
                             (:file "adw-breakpoint-greeter")))))
