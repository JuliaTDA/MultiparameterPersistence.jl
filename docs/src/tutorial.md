# A function-Rips tutorial

```@meta
CurrentModule = MultiparameterPersistence
```

## One square and one questionable observation

Imagine four reliable observations at a square's corners and a fifth observation
far away. Give the square vertices function value 0 and the remote point value
2. At level 0, the remote point is excluded regardless of the Rips scale; at
level 2 it is admitted. The values could represent an externally supplied
outlier score. This package receives them; it does not estimate that score.

```@example function_rips
using MultiparameterPersistence, Tables
points = [[0.,0.], [1.,0.], [1.,1.], [0.,1.], [4.,4.]]
values = [0.,0.,0.,0.,2.]
F = bifiltration(points, values; dim_max=1)
grid = (scales=[0.,1.,sqrt(2),6.], levels=[0.,2.])
H0 = hilbert_function(F; grid..., dim=0)
H1 = hilbert_function(F; grid..., dim=1)
@assert H1.values[:,1] == [0,1,0,0]
@assert H0.values[1,:] == [4,5]
(H0=H0.values, H1=H1.values)
```

Rows correspond to **scales** and columns to **levels**. At `(0,0)` there are
four isolated vertices; at `(0,2)` there are five. At `(1,0)` the square is
connected with one loop. At `(√2,0)` the triangles fill the loop. At scale 6
all five points are connected when level 2 admits them.

```@example function_rips
using CairoMakie

fig = Figure(size=(770, 325), fontsize=16)
for (column, (title, surface, maximum_count, color)) in enumerate((
    ("H₀ · components", H0, 5, "#594099"), ("H₁ · loops", H1, 1, "#127a6d"),
))
    ax = Axis(fig[1, column]; title, xlabel="Sampled Rips scale",
        ylabel=column == 1 ? "Maximum vertex value" : "",
        xticks=(1:4, ["0", "1", "√2", "6"]), yticks=(1:2, ["0", "2"]))
    heatmap!(ax, 1:4, 1:2, surface.values; colormap=["#f0edf6", color],
        colorrange=(0, maximum_count))
    for j in 1:2, i in 1:4
        count = surface.values[i, j]
        text!(ax, i, j; text=string(count), align=(:center, :center), fontsize=22,
            color=count >= 0.7maximum_count ? :white : "#271b38")
    end
    hidespines!(ax)
end
fig
```

*Read both panels at the same grade. At distance 1, raising the level admits
the distant point and adds a component, while leaving the square's loop
intact. The tiles show sampled grades and are spaced evenly for comparison.*

`bifiltration` accepts a vector of equally sized coordinate vectors or a matrix
with **points in columns**. Distances are Euclidean and the scale is the actual
edge-length threshold, with no factor of two. Negative function levels are
valid; they may express any increasing sublevel filtration. To express high
values entering first, supply a transformed value such as `-score` and label
that axis accordingly.

## Inspect the constructed complex

```@example function_rips
@assert length(F.simplices) == length(F.grades)
F
```

Vertex labels are one-based positive integers. A vertex has scale grade 0 and
its supplied function value. An edge's grade uses its length and the larger
endpoint value; higher simplices use their maximum pairwise distance and maximum
vertex value. The constructor includes simplices through dimension
`dim_max+1`: H₁ needs triangles for loop deaths, so `dim_max=1` constructs
vertices, edges, and triangles.

Change the scale and function level to inspect the corresponding subcomplex.
At scale 1 the amber square is a representative of the surviving loop. Raise
the scale to √2 to see the faces enter. At level 2, vertex 5 also enters.
The drawing uses a schematic layout to keep the square legible.

```@example function_rips
using JSON # hide
grade_cuts = [ # hide
    [let C = simplicial_cut(F, (r, a)) # hide
        (; layers=[[collect(s) for s in C if length(s) == d+1] for d in 0:2], # hide
            h0=H0.values[i, j], h1=H1.values[i, j]) # hide
     end for (j, a) in enumerate(grid.levels) # hide
    ] # hide
    for (i, r) in enumerate(grid.scales) # hide
] # hide
HTML("<div hidden id='function-rips-cuts' data-cuts='$(JSON.json(grade_cuts))'></div>") # hide
```

```@raw html
<SimplicialCuts source="function-rips-cuts" />
```

`simplicial_cut(F, (scale, level))` returns all active simplices in the
original vertex labels. In Julia, loading TDAplots adds
`simplicial_plot(F, points; grade=(scale, level))` for drawing these cuts.

This last detail matters for Euler surfaces. They describe the complex **actually
constructed**, including the extra chain dimension, rather than a hypothetical
full simplex at large scale. At level 0 and scale √2 the four-vertex triangle
complex is the boundary of a tetrahedron. Its H₁ is zero but its H₂ is one.
If you need that cavity's death, request `dim_max=2` so the tetrahedron is included.

```@example function_rips
E = euler_surface(F; grid...)
@assert E.values[3,1] == 2
fuller = bifiltration(points, values; dim_max=2)
@assert euler_surface(fuller; grid...).values[3,1] == 1
square_cut = (scales=[sqrt(2)], levels=[0.])
@assert only(hilbert_function(F; square_cut..., dim=2).values) == 1
@assert only(hilbert_function(fuller; square_cut..., dim=2).values) == 0
(Euler_of_triangle_complex=E.values[3,1],
 Euler_with_tetrahedra=euler_surface(fuller; grid...).values[3,1])
```

The four square vertices can be placed at tetrahedron corners to see that
cavity. This is a realization of their abstract incidence structure. Distances
in the original data still determine the grades.

```@example function_rips
using TDAplots

tetrahedron_layout = [(0., 0., 0.), (1., 0., 0.), (0.5, sqrt(3)/2, 0.),
    (0.5, sqrt(3)/6, sqrt(2/3))]
comparison = Figure(size=(760, 330), fontsize=17)
for (column, (complex, heading)) in enumerate((
    (F, "Four faces enclose a cavity"),
    (fuller, "A tetrahedron fills the cavity"),
))
    ax = Axis3(comparison[1, column]; title=heading, aspect=:data, azimuth=3π/2,
        elevation=0.32, perspectiveness=0.20, protrusions=12)
    simplicial_plot!(ax, complex, tetrahedron_layout; grade=(sqrt(2), 0.),
        vertex_labels=true, face_color=("#7867bb", 0.29))
    hidedecorations!(ax)
    hidespines!(ax)
end
Label(comparison[2, 1], "0 tetrahedra · H₂ = 1"; color="#51478a")
Label(comparison[2, 2], "1 tetrahedron · H₂ = 0"; color="#187c70")
comparison
```

With both parameter axes fixed, adding the 3-simplex changes `H₂` from one to
zero and the Euler characteristic from two to one. See
[more ways to draw complexes](https://juliatda.github.io/TDAplots.jl/dev/simplicial.html),
including a triangulated torus.

## Read or export a grid as a table

All grid invariants implement the Tables.jl column interface. Exporting a table
preserves the coordinates attached to every value, so it avoids accidentally
transposing a heatmap or flattening rows in the wrong order.

```@example function_rips
table = Tables.columntable(H1)
@assert length(table.value) == length(grid.scales)*length(grid.levels)
table
```

The columns are `scale`, `level`, and `value`. Within the flattened output,
scale varies first, following Julia's column-major `vec(H1.values)` order.
A plotting library can use `H1.scales`, `H1.levels`, and the explicitly oriented
`H1.values`; confirm its heatmap orientation rather than inferring it from shape.

## A custom bifiltration

You can supply a graded simplicial complex directly. Every simplex needs all
of its faces, with componentwise earlier or equal grades. Vertex labels are
sorted by the constructor; duplicate simplices and repeated vertices are rejected.

```@example custom_complex
using MultiparameterPersistence
F = Bifiltration([(1,), (2,), (1,2)], [(0.,0.), (0.,1.), (1.,1.)])
H = hilbert_function(F; scales=[0.,1.], levels=[0.,1.], dim=0)
@assert H.values == [1 2; 1 1]
H.values
```

The second vertex needs level 1, while the connecting edge needs both scale 1
and level 1. This two-point example will make [generators and relations](invariants.md)
concrete.
