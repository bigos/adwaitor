(declaim (optimize (speed 0) (safety 2) (debug 3)))

;;; (ql:quickload :adw-button-menu-color)
(in-package #:adw-button-menu-color)
;;; (main)

(defparameter *css-colors*
  '("yellow" "red" "orange" "green" "blue" "purple"
    "pink" "cyan" "magenta" "brown" "gray" "white")
  "Common CSS named colors available in the menu.")

(defparameter *root-css-provider* nil
  "Cached GtkCssProvider for the current display.")

(defparameter *current-color-class* "root-color-yellow"
  "Currently applied CSS class on root-box.")

(defun build-root-css (colors)
  "Generate CSS rules for each color in COLORS."
  (format nil "~{~a~^~%~}"
          (mapcar (lambda (color)
                    (format nil "box.root-color-~a { background-color: ~a; background-image: none; }"
                            color color))
                  colors)))

(defun install-root-css (widget)
  "Register CSS provider once for WIDGET's display."
  (let ((display (gtk4:widget-display widget)))
    (unless *root-css-provider*
      (let ((provider (gtk4:make-css-provider)))
        (gtk4:css-provider-load-from-data provider (build-root-css *css-colors*))
        (gtk4:style-context-add-provider-for-display
         display
         provider
         gtk4:+style-provider-priority-application+)
        (setf *root-css-provider* provider)))))

(defun apply-root-color (root-box status-label color)
  "Switch ROOT-BOX's CSS color class to COLOR and update STATUS-LABEL."
  (when *current-color-class*
    (gtk4:widget-remove-css-class root-box *current-color-class*))
  (let ((new-class (format nil "root-color-~a" color)))
    (gtk4:widget-add-css-class root-box new-class)
    (setf *current-color-class* new-class)
    (setf (gtk4:label-text status-label)
          (format nil "Color: ~a" color))
    (warn "color selected: ~a" color)))

(defun build-color-menu-and-actions (window root-box status-label)
  "Create a GMenu of CSS colors and attach a 'color' action group to WINDOW."
  (let ((menu (gio:make-menu))
        (group (gio:make-simple-action-group))
        (select-action (gio:make-simple-action
                        :name "select"
                        :parameter-type (glib:make-variant-type :type-string "s"))))
    (gio:action-map-add-action group select-action)
    (gtk4:widget-insert-action-group window "color" group)

    (gtk4:connect select-action "activate"
                  (lambda (action param)
                    (declare (ignore action))
                    (let ((color (glib:variant-string param)))
                      (apply-root-color root-box status-label color))))

    (dolist (color *css-colors*)
      (gio:menu-append menu (string-capitalize color)
                       (format nil "color.select('~a')" color)))
    menu))

(defun build-header-bar ()
  "Create the Adwaita header bar."
  (let ((header-bar (adw:make-header-bar)))
    (setf (adw:header-bar-title-widget header-bar)
          (adw:make-window-title
           :title (format nil "A menu color selector")
           :subtitle ""))
    header-bar))

(defun build-main-content (window)
  "Construct the UI hierarchy and manage color selection state."
  (let* ((toolbar-view (adw:make-toolbar-view))
         (root-box (gtk4:make-box :orientation gtk4:+orientation-vertical+ :spacing 16))
         (button-box (gtk4:make-box :orientation gtk4:+orientation-horizontal+ :spacing 16))
         (status-label (gtk4:make-label :str "Color: yellow"))
         (color-button (gtk4:make-menu-button)))

    (setf (gtk4:menu-button-label color-button) "Choose Color")

    ;; Center the button horizontally within its allocation, and push it down from the top bar
    (setf (gtk4:widget-halign color-button) gtk4:+align-center+
          (gtk4:widget-halign button-box) gtk4:+align-center+
          (gtk4:widget-margin-top button-box) 24)

    ;; Center the button horizontally within its allocation
    (setf (gtk4:widget-halign color-button) gtk4:+align-center+
          (gtk4:widget-halign button-box) gtk4:+align-center+)

    ;; Style root-box with initial yellow CSS class
    (install-root-css root-box)
    (setf *current-color-class* "root-color-yellow")
    (gtk4:widget-add-css-class root-box *current-color-class*)

    ;; Attach color menu to the button
    (setf (gtk4:menu-button-menu-model color-button)
          (build-color-menu-and-actions window root-box status-label))

    ;; Assemble the main content
    (gtk4:box-append button-box color-button)
    (gtk4:box-append root-box button-box)
    (gtk4:box-append root-box status-label)

    (adw:toolbar-view-add-top-bar toolbar-view (build-header-bar))
    (setf (adw:toolbar-view-content toolbar-view) root-box
          (adw:window-content window) toolbar-view)))

(defun on-activate (app)
  "Signal handler for application activation."
  (let ((window (adw:make-application-window :app app)))
    (build-main-content window)
    (gtk4:window-present window)))

(defun main (&optional argv)
  "Entry point for the Adwaita button menu color application."
  (unless (adw:initialized-p)
    (adw:init))
  (let ((app (adw:make-application
              :application-id "org.example.adw-button-menu-color"
              :flags 0)))
    (gtk4:connect app "activate" #'on-activate)
    (gtk4:application-run app argv)))
