(declaim (optimize (speed 0) (safety 2) (debug 3)))

;; (ql:quickload :adw-breakpoint-greeter)
(in-package #:adw-breakpoint-greeter)
;; (main)

(defun make-greeter ()
  (let* ((bin (adw:make-breakpoint-bin))
         (content (make-box :orientation +orientation-vertical+ :spacing 12))
         (form (make-box :orientation +orientation-horizontal+ :spacing 8))
         (entry (make-entry))
         (button (make-button :label "Greet"))
         (status (make-label :str "Resize the window to rearrange the form."))
         (breakpoint (adw:make-breakpoint
                      :condition (adw:breakpoint-condition-parse "max-width: 480px"))))
    (setf (widget-size-request bin) '(300 150)
          (widget-margin-all content) 16
          (entry-placeholder-text entry) "Your name"
          (widget-hexpand-p entry) t
          (label-wrap-p status) t)
    (widget-add-css-class button "suggested-action")
    (flet ((greet (widget)
             (declare (ignore widget))
             (let ((name (string-trim '(#\Space #\Tab) (editable-text entry))))
               (setf (label-text status)
                     (if (zerop (length name))
                         "Please enter your name."
                         (format nil "Hello, ~A!" name))))))
      (connect button "clicked" #'greet)
      (connect entry "activate" #'greet))
    (box-append form entry)
    (box-append form button)
    (box-append content form)
    (box-append content status)
    (setf (adw:breakpoint-bin-child bin) content)
    (connect breakpoint "apply"
             (lambda (breakpoint)
               (declare (ignore breakpoint))
               (setf (orientable-orientation form) +orientation-vertical+)))
    (connect breakpoint "unapply"
             (lambda (breakpoint)
               (declare (ignore breakpoint))
               (setf (orientable-orientation form) +orientation-horizontal+)))
    (adw:breakpoint-bin-add-breakpoint bin breakpoint)
    bin))

(defun on-activate (app)
  (let ((window (adw:make-application-window :app app))
        (toolbar (adw:make-toolbar-view)))
    (setf (window-title window) "Responsive Greeter"
          (window-default-size window) '(640 240)
          (adw:toolbar-view-content toolbar) (make-greeter)
          (adw:application-window-content window) toolbar)
    (adw:toolbar-view-add-top-bar toolbar (adw:make-header-bar))
    (window-present window)))

(defun main ()
  (let ((app (adw:make-application
              :application-id "org.bohonghuang.libadwaita-example.breakpoint"
              :flags gio:+application-flags-flags-none+)))
    (connect app "activate" #'on-activate)
    (application-run app nil)))
