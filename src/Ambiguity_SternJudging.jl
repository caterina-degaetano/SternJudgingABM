include("Maxmin_utility.jl")

include("SharedFunctions.jl")

include("Priors.jl")


function ambiguity_model_step!(model)

for ag in allagents(model) #previous rounds cooperation doesn't count
        ag.C_given = 0
        ag.C_received = 0
         ag.strategy = :D
    end
#selecting random donor
donor=rand(abmrng(model), allagents(model))

#selecting random recipient forcing it to be different from the donor
 all = collect(allagents(model))
    recipient = rand(abmrng(model), all)
    while recipient.id == donor.id
        recipient = rand(abmrng(model), all)
    end

#gift game
 ambiguity_interact!(donor, recipient, model)

#tracking cooperation
if donor.strategy == :C
    model.coop_window_count += 1
end

if abmtime(model) % model.coop_window == 0
    push!(model.coop_window_log, model.coop_window_count / model.coop_window)
    model.coop_window_count = 0
end


#reputation update in agents' priors
 for observer in allagents(model)
        update_priors!(observer, donor, recipient, model)
 end

#payoff computation
payoff!(recipient, model)
payoff!(donor, model)

#update of the times an agent has played
donor.n_played+=1
recipient.n_played+=1

#update of the average payoff of the playing agents
av_payoff!(donor)
av_payoff!(recipient)
 
#the evolution dynamic
all = collect(allagents(model))

#only a percentage of agents evolve
  evolving = rand(abmrng(model), all, max(1, round(Int, model.p_evolve * length(all))))
    for ag in evolving
       evolution_step!(ag, model)
    end
  
end

include("DataFunctions.jl")


function run_ambiguity(steps, label; kwargs...)

#defining the model
amb_props= AmbiguityModelProps(; kwargs...)
model = StandardABM(Agent; properties=amb_props, scheduler=Schedulers.Randomly(),  model_step! = ambiguity_model_step!)
#populating the model
for i in 1:N
    kind = :COND 
    add_agent!(model; kind=kind, C_given=0, C_received=0, n_played=0, payoff=0.0, av_payoff=0.0, strategy=:C)
end
#filling reputation parameters
model.rep = [[1.0] for _ in 1:N, _ in 1:N]
#finally run the model!
_, data_model = run!(model, steps;
   mdata = [pct_ALLC, pct_ALLD, pct_COND, coop_rate,
             mean_payoff_ALLC, mean_payoff_ALLD, mean_payoff_COND],
             when = model.n_evolve
)

#and access the data
#final_ALLC = mean(data_model.pct_ALLC[end-999:end])
#final_ALLD = mean(data_model.pct_ALLD[end-999:end])
#final_COND = mean(data_model.pct_COND[end-999:end])
#final_coop = mean(data_model.pct_cooperation[end-999:end])

return data_model
end

include("statistics.jl")


function  sweep_ambiguity_info(θ::Symbol, values; steps =10e4)
     results = Vector{DataFrame}()

  for i in values
    data_model = run_ambiguity(steps, "sweep_$(θ)_$(i)" ; Dict(θ => i)...)
    data_model[!, :parameter_value] .= i
    data_model[!, :parameter_name]  .= string(θ)
    push!(results, data_model)
  end
  report 



  t = data_model.step
  p1 = plot(title= "percentage of ALLC overtime")
  p2 = plot(title= "percentage of ALLC overtime")
  p3 = plot(title= "percentage of ALLC overtime")
  for (idx, dm) in enumerate(results)
     plot!(p1, dm.step, dm.pct_ALLC, label="$(θ)=$(b)" )
  end

  for (idx, dm) in enumerate(results)
     plot!(p2, dm.step, dm.pct_ALLD, label="$(θ)=$(b)" )
  end

    for (idx, dm) in enumerate(results)
     plot!(p3, dm.step, dm.pct_COND, label="$(θ)=$(b)" )
  end
  
  display(p1, p2, p3)
end
