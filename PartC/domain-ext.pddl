(define (domain selen-nav-ext)
  ;; Extended lunar domain with astronauts and internal lander areas
  (:requirements :strips :typing)
  (:types rover lander site astronaut area)

  (:predicates
    ;; positions
    (at-rover ?r - rover ?s - site)
    (at-lander ?l - lander ?s - site)
    (link ?s1 - site ?s2 - site)

    ;; associations
    (belongs-to ?r - rover ?l - lander)
    (docked ?r - rover)            ;; rover docked inside its lander

    ;; rover memory / payload (single-slot)
    (buffer-empty ?r - rover)
    (payload-img ?r - rover)
    (payload-scan ?r - rover)

    ;; samples / ore
    (ore-at ?s - site)
    (hauling-ore ?r - rover)       ;; rover carrying a sample
    (bay-empty ?l - lander)        ;; lander bay free to receive a sample
    (bay-loaded ?l - lander)       ;; lander bay contains a sample

    ;; lander internal areas and astronauts
    (area-of ?a - area ?l - lander)   ;; area belongs to a lander
    (is-control ?a - area)            ;; area is control room
    (is-docking ?a - area)            ;; area is docking bay
    (astronaut-at ?x - astronaut ?a - area) ;; astronaut location (area)
  )

  ;; ------------- actions ----------------

  ;; Undock / deploy rover: requires an astronaut in the docking bay of the rover's lander
  (:action undock
    :parameters (?r - rover ?l - lander ?s - site ?a - area ?x - astronaut)
    :precondition (and
      (belongs-to ?r ?l)
      (at-lander ?l ?s)
      (docked ?r)
      (area-of ?a ?l)
      (is-docking ?a)
      (astronaut-at ?x ?a)
    )
    :effect (and
      (not (docked ?r))
      (at-rover ?r ?s)
    )
  )

  ;; Dock (return to lander)
  (:action dock
    :parameters (?r - rover ?l - lander ?s - site)
    :precondition (and
      (belongs-to ?r ?l)
      (at-lander ?l ?s)
      (at-rover ?r ?s)
      (not (docked ?r))
    )
    :effect (and
      (docked ?r)
      (not (at-rover ?r ?s))
    )
  )

  ;; Traverse between sites (requires not docked)
  (:action traverse
    :parameters (?r - rover ?from - site ?to - site)
    :precondition (and
      (at-rover ?r ?from)
      (link ?from ?to)
    )
    :effect (and
      (not (at-rover ?r ?from))
      (at-rover ?r ?to)
    )
  )

  ;; Capture image: requires buffer empty
  (:action capture-img
    :parameters (?r - rover ?s - site)
    :precondition (and
      (at-rover ?r ?s)
      (buffer-empty ?r)
    )
    :effect (and
      (not (buffer-empty ?r))
      (payload-img ?r)
    )
  )

  ;; Perform subsurface scan: requires buffer empty
  (:action perform-scan
    :parameters (?r - rover ?s - site)
    :precondition (and
      (at-rover ?r ?s)
      (buffer-empty ?r)
    )
    :effect (and
      (not (buffer-empty ?r))
      (payload-scan ?r)
    )
  )

  ;; Transmit image: only when rover at same site as its lander AND astronaut in control room of same lander
  (:action tx-img
    :parameters (?r - rover ?l - lander ?s - site ?a - area ?x - astronaut)
    :precondition (and
      (payload-img ?r)
      (belongs-to ?r ?l)
      (at-rover ?r ?s)
      (at-lander ?l ?s)
      (area-of ?a ?l)
      (is-control ?a)
      (astronaut-at ?x ?a)
    )
    :effect (and
      (not (payload-img ?r))
      (buffer-empty ?r)
    )
  )

  ;; Transmit scan (same constraints as tx-img)
  (:action tx-scan
    :parameters (?r - rover ?l - lander ?s - site ?a - area ?x - astronaut)
    :precondition (and
      (payload-scan ?r)
      (belongs-to ?r ?l)
      (at-rover ?r ?s)
      (at-lander ?l ?s)
      (area-of ?a ?l)
      (is-control ?a)
      (astronaut-at ?x ?a)
    )
    :effect (and
      (not (payload-scan ?r))
      (buffer-empty ?r)
    )
  )

  ;; Pick up a sample: rover must be at the site and have empty bay for sample handling (we use hauling-ore)
  (:action pick-sample
    :parameters (?r - rover ?s - site)
    :precondition (and
      (at-rover ?r ?s)
      (ore-at ?s)
      (not (hauling-ore ?r))
    )
    :effect (and
      (hauling-ore ?r)
      (not (ore-at ?s))
    )
  )

  ;; Store sample into lander bay: rover must be at the lander location, lander bay empty,
  ;; AND an astronaut must be in docking bay of that lander
  (:action store-sample
    :parameters (?r - rover ?l - lander ?s - site ?a - area ?x - astronaut)
    :precondition (and
      (hauling-ore ?r)
      (belongs-to ?r ?l)
      (at-rover ?r ?s)
      (at-lander ?l ?s)
      (bay-empty ?l)
      (area-of ?a ?l)
      (is-docking ?a)
      (astronaut-at ?x ?a)
    )
    :effect (and
      (not (hauling-ore ?r))
      (bay-loaded ?l)
      (not (bay-empty ?l))
    )
  )

  ;; Move astronaut between areas (areas belong to same or different landers)
  (:action move-astronaut
    :parameters (?x - astronaut ?from - area ?to - area ?l - lander)
    :precondition (and
      (astronaut-at ?x ?from)
      ;; ensure target area exists (we don't strictly require same lander but area-of facts will tie them)
      (area-of ?to ?l)
    )
    :effect (and
      (not (astronaut-at ?x ?from))
      (astronaut-at ?x ?to)
    )
  )

)
