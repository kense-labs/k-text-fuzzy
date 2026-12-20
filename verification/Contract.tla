---- MODULE Contract ----
\* sync: bc9fa4ff62d7b3e2bc27b175bc62652f07e113fa
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@bc9fa4f
\* anchor accepted: verification/model.k:5@bc9fa4f
\* anchor post: verification/model.k:5@bc9fa4f
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,2,3,4,5,6,7,8}
Observed == {1,2,3,4,5,6,7,8}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@bc9fa4f
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
