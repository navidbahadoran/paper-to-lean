/-
Copyright (c) <year> <Authors>. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: <Authors>
-/
import PaperXModel.Assumptions
import PaperXModel.Estimator

/-!
# Frozen anchor: `thm:main` (Theorem 1)

Source: `paperx_work.tex` l.100–120 [thm:main]. State: `DRAFT_SORRY`.
Do not edit. A change requires a versioned successor; see `anchors.toml`.

<One paragraph in words: what the theorem says, and how the Lean statement encodes
"with probability tending to one", "O_p", "for every minimizer", and so on.>
-/

namespace PaperX

open PaperXModel

/-- **Theorem 1** (thm:main, l.100–120 [thm:main]). <Plain-language statement.> -/
theorem thm_main
    -- SOURCE: the paper's hypotheses, one binder per assumption
    (hA1 : Assumption1 …) (hA2 : Assumption2 …)
    -- STANDING / TYPING: probability space, dimensions, measurability
    … :
    -- conclusion, exactly as the paper states it
    … := by
  sorry   -- sealing replaces this with: exact PaperX.Main.thm_main_final …

end PaperX
