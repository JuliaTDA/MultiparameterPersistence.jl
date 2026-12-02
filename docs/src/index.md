```@raw html
---
layout: home
title: "MultiparameterPersistence.jl"
description: "Build finite bifiltrations and compute exact homology, Hilbert functions, Euler surfaces and slice barcodes in Julia."
landing: {"heading": "Follow topology along two parameters", "summary": "Build finite bifiltrations and compute exact homology, Hilbert functions, Euler surfaces and slice barcodes in Julia.", "actions": [{"text": "Start the guide", "link": "/tutorial.html"}, {"text": "API reference", "link": "/api.html"}], "figure": {"text": "A loop needs the right distance and level", "link": "/examples/loop_window.html", "alt": "A square closes and fills as grades change, with a highlighted loop in the H1 grid."}, "guides": [{"text": "Read the invariants", "link": "/invariants.html", "detail": "Interpret Hilbert, Betti and Euler summaries on a finite grid."}, {"text": "Slices and image floods", "link": "/examples/slices_flood.html", "detail": "Follow a line through a bifiltration or inspect a multicritical image."}, {"text": "Signed measures and MLJ", "link": "/measures.html", "detail": "Use finite-grid summaries as features for learning."}]}
---
```

```@meta
CurrentModule = MultiparameterPersistence
```

**See a loop appear and fill at a fixed distance.** Follow two paths across the same bifiltration in [A loop needs the right distance and level](examples/loop_window.md).


A single Rips scale asks whether nearby points form connected pieces or holes.
But scale alone cannot express “connect nearby points **while also excluding
points with a high outlier score**.” A function-Rips bifiltration keeps both
choices: a distance scale `r` and a vertex-function threshold `a`.

A simplex enters at the grade
``(\max_{i,j\in\sigma}\|x_i-x_j\|,\ \max_{i\in\sigma}f(x_i))``. It is active
at `(r,a)` when both coordinates of its grade are at most those thresholds.
Raising either parameter adds simplices; two grades can be incomparable when
one has a smaller scale and a larger level. That partial order is why the
one-dimensional barcode picture is not a complete description here.

![The componentwise order: a simplex is active northeast of its grade; two grades can be incomparable.](assets/grade_order.svg)

This package computes exact F₂ homology and inclusion maps on small finite
two-parameter complexes. Its dense algorithms make intermediate mathematical
objects understandable and small examples reproducible. It does not compute
a complete classification of arbitrary multiparameter modules.

| Task | API | Result |
| --- | --- | --- |
| Build function-Rips from coordinates and values | [`bifiltration`](@ref) | [`Bifiltration`](@ref) |
| Supply your own simplices and valid grades | [`Bifiltration`](@ref) | Downward-closed graded complex |
| Supply several minimal grades per simplex | [`MulticriticalBifiltration`](@ref) | Downward-closed graded complex |
| Build a discretized Sublevel Flood complex | [`sublevel_flood`](@ref) | [`MulticriticalBifiltration`](@ref) |
| Compute homology along an affine line | [`slice_barcode`](@ref) | Persistence diagram |
| Count homology classes at each grade | [`hilbert_function`](@ref) | [`GridInvariant`](@ref) |
| Count simplices with alternating signs | [`euler_surface`](@ref) | Euler `GridInvariant` |
| Count generators, relations, and their dependencies | [`bigraded_betti`](@ref) | `beta0`, `beta1`, `beta2` grids |
| Encode a grid or exact Euler data by atoms | [`signed_measure`](@ref) | [`SignedMeasure`](@ref) |
| Evaluate shared Gaussian test functions | [`MeasureVectorizer`](@ref) | Fixed-length feature vector |
| Fit shared centers through an optional MLJ adapter | [`measure_vectorizer_model`](@ref) | Unsupervised transformer |

## Install and choose a small example

Use Julia ≥1.10. Install the subpackage from a local checkout.

```julia
using Pkg
Pkg.activate("multiparameter-example")
Pkg.develop(path="MultiparameterPersistence.jl")
```

You can also add the subpackage directly from GitHub.

```julia
using Pkg
Pkg.activate("multiparameter-example")
Pkg.add(url="https://github.com/JuliaTDA/MultiparameterPersistence.jl")
```

Both installations support Function-Rips, Sublevel Flood and grid invariants.
Load `MLJModelInterface` to use the optional transformer.

### Enable slice barcodes

`using JuliaTDA` loads the slice-barcode extension automatically. In a
standalone environment, add the two companion packages in one transaction.

```julia
Pkg.add([
    PackageSpec(url="https://github.com/JuliaTDA/PersistenceDiagrams.jl"),
    PackageSpec(url="https://github.com/JuliaTDA/Ripserer.jl"),
])
using MultiparameterPersistence, TDARipserer, TDAPersistenceDiagrams
```

With local checkouts, use `Pkg.develop` with the two local package paths in
place of the URL specifications.

```@example first_square
using MultiparameterPersistence
points = [[0.,0.], [1.,0.], [1.,1.], [0.,1.]]
F = bifiltration(points, zeros(4); dim_max=1)
H = hilbert_function(F; scales=[0.,1.,sqrt(2)], levels=[0.], dim=1)
@assert H.values[:,1] == [0,1,0]
H.values
```

At scale 1 the square's four sides form a loop. At √2, diagonals and triangles
fill it. The [tutorial](tutorial.md) adds a point excluded by the second
parameter. Then [Understanding the invariants](invariants.md) separates homology
counts from algebraic generators and relations. Finish with [Signed measures
and MLJ](measures.md) and [Limits and reproducibility](practical.md) before
using the results as machine-learning features.
