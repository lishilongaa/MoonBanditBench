///|
fn main {
  let bernoulli = @bench.demo_bernoulli_env()
  let epsilon = @bench.run_epsilon_greedy(bernoulli, rounds=48, epsilon=0.12)
  let ucb = @bench.run_ucb1(@bench.demo_bernoulli_env(), rounds=48, exploration=1.25)
  let ts = @bench.run_thompson_sampling(@bench.demo_bernoulli_env(), rounds=48)
  let contextual = @bench.run_linucb(@bench.demo_contextual_env(), alpha=0.7)

  println("MoonBanditBench demo")
  println(@bench.summarize_report(epsilon))
  println(@bench.summarize_report(ucb))
  println(@bench.summarize_report(ts))
  println(@bench.summarize_report(contextual))
  println(epsilon.compact_line())
  println("")
  println("Markdown preview")
  println(epsilon.to_markdown())
  println("")
  println("CSV preview")
  println(epsilon.csv)
}
