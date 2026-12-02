function _hilbert_values(grades::Vector{Vector{_Bigrade}}, x, y, incidence::_BoundaryIncidence)
    (; cells, higher, down, up, nlower) = incidence
    down_basis = Vector{Union{Nothing,BitSet}}(nothing, nlower)
    up_basis = Vector{Union{Nothing,BitSet}}(nothing, length(cells))
    values = zeros(Int, length(x), length(y))
    for (j, level) in enumerate(y), (i, scale) in enumerate(x)
        grade = (scale, level)
        fill!(down_basis, nothing)
        fill!(up_basis, nothing)
        count = 0
        for (id, column) in zip(cells, down)
            if _active_grade(grades[id], grade)
                count += 1 - _raise_rank!(down_basis, column)
            end
        end
        for (id, column) in zip(higher, up)
            if _active_grade(grades[id], grade)
                count -= _raise_rank!(up_basis, column)
            end
        end
        values[i, j] = count
    end
    return values
end

function euler_surface(F::MulticriticalBifiltration; scales, levels, max_grid=4096)
    x, y = _grid(scales, levels; max_grid)
    values = zeros(Int, length(x), length(y))
    for (simplex, grades) in zip(F.simplices, F.grades)
        sign = isodd(length(simplex)) ? 1 : -1
        for (j, level) in enumerate(y), (i, scale) in enumerate(x)
            if _active_grade(grades, (scale, level))
                values[i, j] += sign
            end
        end
    end
    return GridInvariant(x, y, values)
end
