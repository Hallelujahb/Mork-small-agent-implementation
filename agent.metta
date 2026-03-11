;; psi agent setup
(Type Tank)
(Type Drive)

;; metabolic decay, when energy level drops over time
(exec (0 0) 
    ( , (tank $id $level) 
        (decay-rate $id $drop) ) 
    ( , (tank $id (minus $level $drop)) 
        (exec (0 1)) ))

;; familial relation
(exec (1 0)
    ( , (parent $papa $p1) 
        (parent $papa $p2) 
        (not-equal $p1 $p2) ) 
    ( , (family $p1 $p2) 
        (exec (1 1)) ))

;; if arousal is less than limit, the agent starts stressing
(exec (1 1)
    ( , (tank $id $current) 
        (limit $id $goal) 
        (less-than $current $goal) )
    ( , (arousal (S Z)) 
        (exec (2 0)) ))

;; if stressed talk to sibling
(exec (2 0) 
    ( , (arousal (S $any)) 
        (tank affiliation $level) 
        (family self $brother) )
    ( , (urge (interact $brother)) 
        (exec (2 1)) ))

;; the agent's data

;; energy stats
(tank energy (S (S (S Z))))
(limit energy (S (S (S (S Z)))))
(decay-rate energy (S Z))

;; social affiliation stats
(tank affiliation (S Z))
(limit affiliation (S (S Z)))
(decay-rate affiliation (S Z))

;; family facts
(parent abebe self)   ;; abebe is the father of the agent
(parent abebe bekele) ;; abebe is also bekele's father

;; check for metabolism ( the agent's energy )
!(match &self (exec (0 0) ( , (tank energy $l) (decay-rate energy $d) ) $res)
   (match &self (tank energy $val)
      (match &self (decay-rate energy $rate)
         (println! ("metabolism: energy is at" $val "and dropping by" $rate)))))

;; how agent sees his sibling as family
!(match &self (exec (1 0) ( , (parent $papa self) (parent $papa bekele) $diff ) $res)
   (match &self (parent $p self)
      (match &self (parent $p bekele)
         (println! ("family: bekele and self are siblings through" $p)))))

;; looking for an interaction with his sibling (bekele)
!(match &self (exec (2 0) ( , (arousal $s) (tank affiliation $l) (family self $brother) ) $res)
   (match &self (parent $p self)
      (match &self (parent $p $sibling)
         (println! ("psi-urge: arousal is high, seeking interaction with" $sibling)))))