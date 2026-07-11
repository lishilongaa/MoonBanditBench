test "epsilon-greedy returns a full trace" {
  let report = run_epsilon_greedy(demo_bernoulli_env(), rounds=24, epsilon=0.15)
  @test.assert_eq(report.policy, "epsilon-greedy")
  @test.assert_eq(report.rounds, 24)
  @test.assert_eq(report.trace.length(), 24)
  @test.assert_eq(report.csv.length() > 50, true)
}

test "ucb1 and thompson sampling both run" {
  let ucb = run_ucb1(demo_bernoulli_env(), rounds=24, exploration=1.1)
  let ts = run_thompson_sampling(demo_bernoulli_env(), rounds=24)
  @test.assert_eq(ucb.rounds, 24)
  @test.assert_eq(ts.rounds, 24)
  @test.assert_eq(ucb.total_regret >= 0.0, true)
  @test.assert_eq(ts.total_regret >= 0.0, true)
}

test "report markdown and csv stay readable" {
  let report = run_epsilon_greedy(demo_bernoulli_env(), rounds=12, epsilon=0.2)
  let markdown = report.to_markdown()
  @test.assert_eq(markdown.contains("epsilon-greedy"), true)
  @test.assert_eq(markdown.contains("total regret"), true)
  @test.assert_eq(report.csv.contains("policy,round,arm"), true)
}
