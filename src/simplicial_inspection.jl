const _ExplicitBifiltration = Union{Bifiltration,MulticriticalBifiltration}

"""
    simplicial_cut(F, (scale, level))

Return the active simplices of a [`Bifiltration`](@ref) or
[`MulticriticalBifiltration`](@ref) as tuples of the original vertex labels.
An active simplex has at least one birth grade componentwise at or below
the supplied cut. Infinite thresholds select an entire axis or an empty cut.
"""
function simplicial_cut(F::_ExplicitBifiltration, grade::Tuple{Real,Real})
    any(isnan, grade) && throw(ArgumentError("cut thresholds cannot be NaN"))
    return Tuple{Vararg{Int}}[
        s for (s, g) in zip(F.simplices, F.grades) if _at_cut(g, grade)
    ]
end

_at_cut(grade::_Bigrade, cut) = _grade_precedes(grade, cut)
_at_cut(grades::Vector{_Bigrade}, cut) = _active_grade(grades, cut)

function Base.summary(io::IO, F::_ExplicitBifiltration)
    n = length(F.simplices)
    print(io, nameof(typeof(F)), " with ", n, n == 1 ? " simplex" : " simplices")
end

Base.show(io::IO, F::_ExplicitBifiltration) = summary(io, F)

function Base.show(io::IO, ::MIME"text/plain", F::_ExplicitBifiltration)
    summary(io, F)
    isempty(F.simplices) && return

    counts = zeros(Int, maximum(length, F.simplices))
    examples = zeros(Int, length(counts))
    for (i, s) in enumerate(F.simplices)
        d = length(s)
        counts[d] += 1
        iszero(examples[d]) && (examples[d] = i)
    end
    print(io, " (dimension ", length(counts) - 1, ")\n  ")
    names = (("vertex", "vertices"), ("edge", "edges"), ("triangle", "triangles"),
        ("tetrahedron", "tetrahedra"))
    print(io, join((d <= length(names) ? "$n $(names[d][n == 1 ? 1 : 2])" :
        "$n in dimension $(d - 1)" for (d, n) in pairs(counts)), " · "))
    limit = min(length(counts), clamp(displaysize(io)[1] - 4, 0, 4))
    limit == 0 && return
    print(io, "\n  Sample simplex => ",
        F isa Bifiltration ? "birth grade" : "minimal birth grades")
    for i in Iterators.take(filter(!iszero, examples), limit)
        print(io, "\n    ")
        show(io, F.simplices[i])
        print(io, " => ")
        _show_birth_grade(io, F.grades[i])
    end
end

_show_birth_grade(io, grade::_Bigrade) = show(io, grade)

function _show_birth_grade(io, grades::Vector{_Bigrade})
    print(io, '[')
    for (i, g) in enumerate(Iterators.take(grades, 3))
        i > 1 && print(io, ", ")
        show(io, g)
    end
    length(grades) > 3 && print(io, ", …")
    print(io, ']')
end
