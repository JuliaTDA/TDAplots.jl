# Draw a simplicial complex

The same graph can belong to two different simplicial complexes. Draw the
actual faces to see whether the three edges enclose a hole. For a cover nerve,
all three cover elements must share an observation to create a face.

## A triangle can be a loop or a face

```@example nerves
using CairoMakie, TDAplots

pairwise = [[1, 2], [2, 3], [1, 3]]
common  = [[1, 2, 4], [2, 3, 4], [1, 3, 4]]
positions = [(-1., 0.), (1., 0.), (0., sqrt(3))]
loop = [(1, 2), (2, 3), (1, 3)]
cloud = EuclideanSpace(collect(1.:4.))
hollow = Nerves.make_graph(cloud, pairwise, Nerves.SimplicialNerve())
filled = nerve_2d(common)
@assert Set(simplices(hollow, 1)) == Set(simplices(filled, 1))
@assert isempty(collect(simplices(hollow, 2)))
@assert collect(simplices(filled, 2)) == [(1, 2, 3)]

fig = Figure(size=(740, 330))
for (col, (K, title)) in enumerate(((hollow, "Three pairwise intersections"),
        (filled, "One common intersection")))
    ax = Axis(fig[1, col]; title, aspect=DataAspect())
    simplicial_plot!(ax, K, positions; highlight=col == 1 ? loop : (),
        vertex_labels=true, markersize=11, linewidth=2)
    limits!(ax, -1.35, 1.35, -.25, 2.)
    hidedecorations!(ax)
    hidespines!(ax)
end
fig
```

The two panels use the same vertex positions and edges. The left panel
highlights the three-edge cycle. The right panel shades the actual face.
The plotting interface accepts both nerve representations directly.

## Follow a cycle on a triangulated torus

This complex has periodic seams in both directions. Its faces are the
triangles of the construction, and its amber edges follow one circuit around
the torus.

```@example torus
using CairoMakie, TDAplots

n, m = 24, 12
vertex(i, j) = 1 + mod(i, n) + n * mod(j, m)
positions = [((2.0 + .68cospi(2j/m)) * cospi(2i/n),
              (2.0 + .68cospi(2j/m)) * sinpi(2i/n), .68sinpi(2j/m))
             for j in 0:m-1 for i in 0:n-1]
triangles = NTuple{3,Int}[]
for j in 0:m-1, i in 0:n-1
    a, b = vertex(i, j), vertex(i+1, j)
    c, d = vertex(i+1, j+1), vertex(i, j+1)
    push!(triangles, (a, b, c), (a, c, d))
end
edges = sort!(collect(Set(minmax(a, b) for (x, y, z) in triangles
    for (a, b) in ((x, y), (y, z), (z, x)))))
torus = Tuple{Vararg{Int}}[[(v,) for v in eachindex(positions)]; edges; triangles]
@assert length(positions) - length(edges) + length(triangles) == 0
cycle = [(vertex(i, 0), vertex(i+1, 0)) for i in 0:n-1]

simplicial_plot(torus, positions; dimensions=(1, 2), highlight=cycle,
    figure=(size=(650, 460), figure_padding=10),
    axis=(azimuth=5.2, elevation=.65, perspectiveness=.15, protrusions=0),
    edge_color=("#4f437c", .30), face_color="#b7a8e0",
    highlight_color="#a84711", linewidth=.7)
```

In a local Makie session, use an interactive backend such as GLMakie to
rotate the 3D axes. To inspect around a vertex, use `star=vertex_label`.

## Inspect a cut of a bifiltration

When MultiparameterPersistence is loaded, the same functions accept
`simplicial_plot(F, positions; grade=(scale, level))`. The grade selects the
active simplices. The coordinates only determine how to draw them. Set
`dimensions=(0, 1)` for the graph, add `2` to display its triangular faces,
or include `3` with 3D positions to display tetrahedra.
[Explore the function-Rips cuts and tetrahedron comparison](https://juliatda.github.io/MultiparameterPersistence.jl/dev/tutorial.html#Inspect-the-constructed-complex).
