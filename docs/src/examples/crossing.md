# Does this crossing connect?

![On the left, the Ball Mapper graph has two horizontal disconnected paths with one node outlined in red. On the right, the observations appear as an X in the horizontal projection and the selected node highlights points on only one of its diagonals.](../assets/crossing.png)

From above, two strands of points form an X. From the side, one strand runs
above the other. Use the same observations to build a Ball Mapper in 3D,
then use the linked explorer to see which strand supplies the members of a
node that sits at the apparent crossing.

## Keep the metric and the projection separate

In the [complete Julia example](https://github.com/JuliaTDA/TDAplots.jl/blob/main/docs/src/examples/crossing.jl), both strands have 41 points.
Five landmark indices are selected on each strand. The Ball Mapper radius
is 0.41 in the original 3D units, and the strands sit 1.6 units apart in
height. The graph is computed in that geometry.

```julia
M = ball_mapper(X, landmarks, 0.41)
heights = node_colors(M, last.(X))
positions = layout_generic(M, centers -> centers[[1, 3], :])
```

The `layout_generic` function receives the matrix of member centroids.
Selecting rows 1 and 3 gives horizontal position and height for each node.
The right panel will instead display the first two coordinates of each
observation.

```@example crossing
include(joinpath(pwd(), "crossing.jl")) # hide
(components=length(connected_components(M.g)), nodes=length(M.C),
 covered_observations=length(unique(vcat(M.C...))))
```

## Follow a node back to the data

```@example crossing
explorer = mapper_explorer(M; layout_function=_ -> positions, dims=[1, 2],
                           node_values=heights, node_size=fill(25, length(M.C)))
explorer.selected_node[] = selected
ids = M.C[explorer.selected_node[]]
(; selected_node=selected, member_count=length(ids), member_heights=unique(z[ids]))
```

The highlighted points belong to the upper strand. A point at the crossing
in the horizontal projection can have a different height and fall outside
the selected ball. Use the graph edges and the original indices to inspect
connectivity. A display projection changes what you see on the right while
`M.C` continues to index the original observations.

For a clickable desktop view, use GLMakie in the setup and construct the
explorer with `inspector=true`. For a static export, run `julia --project=docs
docs/src/examples/crossing.jl` from the package checkout. It writes `crossing.png`
to the working directory. Pass a path as the final argument to choose a different
output. The
[Mapper tutorial](../mapper.md) walks through both approaches and the
[layout guide](../layouts.md) explains when to use a graph-derived layout.
