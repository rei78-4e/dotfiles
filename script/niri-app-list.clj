#!/usr/bin/env bb

(require '[babashka.process :refer [shell sh process]]
         '[cheshire.core :as json]
         '[clojure.string :as str])

(defn print-err [s] (binding [*out* *err*]
  (println s)))

(def table
  {
    #"(?i)^.*ghostty.*$" ""
    #"(?i)^.*chrom.*$" ""
    #"(?i)^.*kitty.*$" "󰄛"
    #"(?i)^.*zed.*$" "󰰶"
  })

(defn lookup [table input default]
  (let [input (or input "")]
  (or (some (fn [[re v]] (when (re-matches re input) v)) table)
      default)))

(defn id2icon [s]
  (lookup table s "󰟢"))

(let [{:keys [exit out err]}
  (->> (json/parse-string (:out (sh "niri" "msg" "--json" "windows")) true)
       (map (fn [{:keys [id title app_id]}]
       (str id "\u0000display\u001f" (id2icon app_id) " " title)))
       (str/join "\n")
       (#(as-> % lst (:out (sh {:in lst} "rofi" "-dmenu" "-p" ""))))
       (str/trim)
       (#(as-> % id (let [{:keys [out err exit]} (sh "niri" "msg" "action" "focus-window" "--id" id)]
         {:exit exit :out out :err err}))))]
  (when-not (str/blank? out) (println out))
  (when-not (str/blank? err) (print-err err))
  exit
)
