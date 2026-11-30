(declaim (optimize (speed 0) (safety 2) (debug 3)))

;; (ql:quickload :adw-breakpoint-greeter)
(in-package #:adw-breakpoint-greeter)
;; (main)

(defun make-greeter ()
  (let* ((bin (adw:make-breakpoint-bin))
         (content (gtk4:make-box :orientation gtk4:+orientation-vertical+ :spacing 12))
         (form (gtk4:make-box :orientation gtk4:+orientation-horizontal+ :spacing 8))
         (entry (gtk4:make-entry))
         (button (gtk4:make-button :label "Greet"))
         (status (gtk4:make-label :str "Resize the window to rearrange the form."))
         (breakpoint (adw:make-breakpoint
                      :condition (adw:breakpoint-condition-parse "max-width: 480px"))))
    (setf (gtk4:widget-size-request bin) '(300 150)
          (gtk4:widget-margin-all content) 16
          (gtk4:entry-placeholder-text entry) "Your name"
          (gtk4:widget-hexpand-p entry) t
          (gtk4:label-wrap-p status) t)
    (gtk4:widget-add-css-class button "suggested-action")
    (flet ((greet (widget)
             (declare (ignore widget))
             (let ((name (string-trim '(#\Space #\Tab) (gtk4:editable-text entry))))
               (setf (gtk4:label-text status)
                     (if (zerop (length name))
                         "Please enter your name."
                         (format nil "Hello, ~A!" name))))))
      (gtk4:connect button "clicked" #'greet)
      (gtk4:connect entry "activate" #'greet))
    (gtk4:box-append form entry)
    (gtk4:box-append form button)
    (gtk4:box-append content form)
    (gtk4:box-append content status)
    (setf (adw:breakpoint-bin-child bin) content)
    (gtk4:connect breakpoint "apply"
             (lambda (breakpoint)
               (declare (ignore breakpoint))
               (setf (gtk4:orientable-orientation form) gtk4:+orientation-vertical+)))
    (gtk4:connect breakpoint "unapply"
             (lambda (breakpoint)
               (declare (ignore breakpoint))
               (setf (gtk4:orientable-orientation form) gtk4:+orientation-horizontal+)))
    (adw:breakpoint-bin-add-breakpoint bin breakpoint)
    bin))

(defun on-activate (app)
  (let ((window (adw:make-application-window :app app))
        (toolbar (adw:make-toolbar-view)))
    (setf (gtk4:window-title window) "Responsive Greeter"
          (gtk4:window-default-size window) '(640 240)
          (adw:toolbar-view-content toolbar) (make-greeter)
          (adw:application-window-content window) toolbar)
    (adw:toolbar-view-add-top-bar toolbar (adw:make-header-bar))
    (gtk4:window-present window)))

(defun main ()
  (let ((app (adw:make-application
              :application-id "org.bohonghuang.libadwaita-example.breakpoint"
              :flags gio:+application-flags-flags-none+)))
    (gtk4:connect app "activate" #'on-activate)
    (gtk4:application-run app nil)))
