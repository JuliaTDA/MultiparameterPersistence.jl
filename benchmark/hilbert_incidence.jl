using MultiparameterPersistence
using Statistics: median

function measure(f)
    f() # warm compilation
    trials = [@timed f() for _ in 1:9]
    return (ms=1000median(t.time for t in trials), bytes=median(t.bytes for t in trials))
end

function benchmark_hilbert_incidence()
    points = [[r * cospi(i / 36), r * sinpi(i / 36)] for r in (1.0, 1.18) for i in 0:71]
    levels = [0.5 * (1 + x[1] / 1.18) for x in points]
    F = bifiltration(points, levels; dim_max=1, max_scale=0.25)
    P = prepare_hilbert(F; dim=1)
    println("Julia ", VERSION, " | ", length(F.simplices), " simplices")
    println("Preparing H₁: ", measure(() -> prepare_hilbert(F; dim=1)))
    println("Retained bytes: ", Base.summarysize(P))
    for resolution in (3, 15)
        grids = [(scales=range(0.04, r; length=resolution),
            levels=range(0.12, a; length=resolution))
                 for (r, a) in zip(range(0.20, 0.25; length=12), range(0.75, 1.0; length=12))]
        ordinary() = [hilbert_function(F; grid..., dim=1).values for grid in grids]
        prepared() = [hilbert_function(P; grid...).values for grid in grids]
        @assert prepared() == ordinary()
        println(resolution, " × ", resolution, " (12 grids)")
        println("  ordinary: ", measure(ordinary))
        println("  prepared: ", measure(prepared))
    end
end

benchmark_hilbert_incidence()
