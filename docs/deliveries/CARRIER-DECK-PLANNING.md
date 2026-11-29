# Carrier deck cycle: game design, not yet integrated

[USS Essex, NHHC 80-G-68097](https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nara-series/80-g/80-G-60000/80-G-68097.html)
shows aircraft grouped on different deck sections, including folded and parked
deck groupings documented in [80-G-K-698](https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nara-series/80-g-k/80-G-K-00001/80-g-k-698-uss-essex--cv-9-.html).
This supports a pre-spotted deck as one visual starting state, not a universal
fighter placement rule or a universal elevator sequence. Use reference photos
for static appearance and model-specific geometry, not for operational schedules.

Game abstraction: each ship owns one controller and one queue. Ready deck
aircraft can leave one at a time. An elevator move reserves both the lift and
an available slot; the shared deck state arbitrates departure or recovery.
Blocked actions display a reason. Tracking per-aircraft occupancy avoids
duplicates when swapping between automated spectator and player priorities.

First milestone: deterministic visual demo with a few parked aircraft,
one elevator replenishment, and a switch to recovery. The existing Essex
showcase verifies single-plane elevator transfer only; neither the new
multi-aircraft controller nor actual landing is implemented in this delivery.
