@testset "Simplicial inspection and reusable Hilbert incidence" begin
    F = bifiltration([[0., 0.], [1., 0.], [1., 1.], [0., 1.], [4., 4.]],
        [0., 0., 0., 0., 2.]; dim_max=1)
    @test occursin("5 vertices · 10 edges · 10 triangles", sprint(show, MIME"text/plain"(), F))
    @test occursin("(1, 2, 3) =>", sprint(show, MIME"text/plain"(), F))
    @test isempty(simplicial_cut(F, (-Inf, Inf)))
    @test simplicial_cut(F, (Inf, Inf)) == F.simplices
    @test_throws ArgumentError simplicial_cut(F, (NaN, 2))
    loop = simplicial_cut(F, (1, 0))
    @test length(loop) == 8 && all(s -> length(s) <= 2, loop)
    multi = MulticriticalBifiltration([(1,), (2,), (1, 2)],
        [[(0, 0), (-2, 2)], [(0, 0)], [(1, 0), (0, 1)]])
    @test (1,) in simplicial_cut(multi, (-1, 2))
    @test (1, 2) in simplicial_cut(multi, (0, 1))
    @test (1, 2) ∉ simplicial_cut(multi, (0, 0))
    @test occursin("minimal birth grades", sprint(show, MIME"text/plain"(), multi))

    grid = (scales=[0., 1., sqrt(2), 6.], levels=[0., 2.])
    for complex in (F, multi), dim in (0, 1, 2, typemax(Int))
        prepared = prepare_hilbert(complex; dim)
        expected = hilbert_function(complex; grid..., dim).values
        @test hilbert_function(prepared; grid...).values == expected
        @test fetch(Threads.@spawn hilbert_function(prepared; grid...)).values == expected
    end
    prepared = prepare_hilbert(F; dim=0)
    old = hilbert_function(prepared; grid...).values
    F.grades[5] = (0., -1.)
    @test hilbert_function(prepared; grid...).values == old
    @test hilbert_function(F; grid...).values != old
    @test_throws ArgumentError hilbert_function(prepared; grid..., max_chain=1)
end
