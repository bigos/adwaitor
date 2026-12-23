(declaim (optimize (speed 0) (safety 2) (debug 3)))

;;; (ql:quickload :adw-button-menu-color)
(in-package #:adw-button-menu-color)
;;; (main)

;; inspired by
;; https://drcuis.github.io/DesignGUI/Menu.html
;; Figure 4.8

(defparameter *css-colors*
  '("yellow" "red" "orange" "green" "blue" "purple"
    "pink" "cyan" "magenta" "brown" "gray" "white" "black"))

(defparameter *root-css-provider* nil)
(defparameter *current-color* "yellow")

(defun color-class (color)
  (format nil "root-color-~a" color))

(defun install-root-css (widget)
  (unless *root-css-provider*
    (let* ((provider (gtk4:make-css-provider))
           (color-rules
             (mapcar (lambda (c)
                       (format nil "box.~a { background-color: ~a; background-image: none; }"
                               (color-class c) c))
                     *css-colors*))
           (button-css
             (list "menubutton.color-chooser-btn > button { background-color: #3a3a3c; background-image: none; color: #ffffff; }"
                   "menubutton.color-chooser-btn > button:hover { background-color: #4a4a4d; background-image: none; }"
                   "menubutton.color-chooser-btn > button:active { background-color: #2a2a2c; background-image: none; }"))
           (css (format nil "~{~a~^~%~}" (append color-rules button-css))))
      (gtk4:css-provider-load-from-data provider css)
      (gtk4:style-context-add-provider-for-display (gtk4:widget-display widget)
                                                   provider
                                                   gtk4:+style-provider-priority-application+)
      (setf *root-css-provider* provider))))

(defun apply-root-color (root-box status-label color)
  "Change the CSS color of the widget."
  ;; remove previous color
  (when *current-color*
    (gtk4:widget-remove-css-class root-box (color-class *current-color*)))
  ;; set the color
  (setf *current-color* color)
  (gtk4:widget-add-css-class root-box (color-class color))
  ;; adjust the status label
  (setf (gtk4:label-text status-label) (format nil "Color: ~a" color)))

(defun build-color-menu-and-actions (window root-box status-label)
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
                    (apply-root-color root-box status-label (glib:variant-string param))))
    (dolist (color *css-colors* menu)
      (gio:menu-append menu (string-capitalize color)
                       (format nil "color.select('~a')" color)))))

(defun build-header-bar ()
  (let ((header-bar (adw:make-header-bar)))
    (setf (adw:header-bar-title-widget header-bar)
          (adw:make-window-title :title "A menu color selector" :subtitle ""))
    header-bar))

(defun build-main-content (window)
  (let* ((toolbar-view (adw:make-toolbar-view))
         (root-box (gtk4:make-box :orientation gtk4:+orientation-vertical+ :spacing 16))
         (button-box (gtk4:make-box :orientation gtk4:+orientation-horizontal+ :spacing 16))
         (status-label (gtk4:make-label :str "Color: yellow"))
         (color-button (gtk4:make-menu-button)))

    (setf (gtk4:menu-button-label color-button) "Choose Color"
          (gtk4:widget-halign color-button) gtk4:+align-center+
          (gtk4:widget-halign button-box) gtk4:+align-center+
          (gtk4:widget-margin-top button-box) 24
          (gtk4:menu-button-menu-model color-button)
          (build-color-menu-and-actions window root-box status-label))
    (gtk4:widget-add-css-class color-button "color-chooser-btn")


    (install-root-css root-box)
    (gtk4:widget-add-css-class root-box (color-class *current-color*))

    (dolist (child (list button-box status-label))
      (gtk4:box-append root-box child))
    (gtk4:box-append button-box color-button)

    (adw:toolbar-view-add-top-bar toolbar-view (build-header-bar))
    (setf (adw:toolbar-view-content toolbar-view) root-box
          (adw:window-content window) toolbar-view)))

(defun on-activate (app)
  (let ((window (adw:make-application-window :app app)))
    (build-main-content window)
    (gtk4:window-present window)))

(defun main (&optional argv)
  (unless (adw:initialized-p)
    (adw:init))
  (let ((app (adw:make-application
              :application-id "org.example.adw-button-menu-color"
              :flags 0)))
    (gtk4:connect app "activate" #'on-activate)
    (gtk4:application-run app argv)))
