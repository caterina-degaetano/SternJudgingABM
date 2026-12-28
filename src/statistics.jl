#statistics about noisy model
function sweep_noisy_coop(runs::Int64, steps::Float64)
    results = Vector{Vector{Float64}}()
    times=Int[]
    for i in 1:runs
        data_model = run_noisy_info(steps, "$(i)")
        push!(results, data_model.coop_rate)
        times = data_model.time
    end
            
    return  reduce(hcat, results), times
end

function reach_point_noisy(runs::Int64, steps::Float64, p::Float64)
results, times= sweep_noisy_coop(runs, steps)
 x= Int[]
  for i in axes(results,2)
  idx= findfirst(<(p), results[:, i]) 
    if isnothing(idx)
        push!(x, times[end] +(times[end]-times[end -1])) #the last part is to have steps+coop_window for run that never surpass the treshold
    else
        push!(x, times[idx])
    end
  end
return x
end

#statistics about ambiguity model
function sweep_ambiguity_coop(runs::Int64, steps::Float64)
    results = Vector{Vector{Float64}}()
    times=Int[]
    for i in 1:runs
        data_model = run_ambiguity(steps, "$(i)")
        push!(results, data_model.coop_rate)
        times = data_model.time
    end
   
    return  reduce(hcat, results), times
end

function reach_point_ambiguity(runs::Int64, steps::Float64, p::Float64)
results, times= sweep_ambiguity_coop(runs, steps)
 x= Int[]
  for i in axes(results,2)
  idx= findfirst(<(p), results[:, i]) 
    if isnothing(idx)
        push!(x, times[end] +(times[end]-times[end -1])) #the last part is to have steps+coop_window for run that never surpass the treshold
    else
        push!(x, times[idx])
    end
  end
return x
end



function ambiguity_coop(runs::Int64, steps::Float64)
  results= sweep_ambiguity_coop(runs, steps)

  m= vec(mean(results, dims=2))

  s= vec(std(results, dims=2))

  return m, s
end

#tests 

function coop_decay(runs::Int64, steps::Float64, p::Float64)
    x=reach_point_ambiguity(runs, steps, p)
    y=reach_point_noisy(runs, steps, p)
    println("std(x) = ", std(x))
    println("std(y) = ", std(y))
    test= UnequalVarianceTTest(x,y)
    return mean(x)-mean(y), pvalue(test)
end