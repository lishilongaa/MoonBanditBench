test "linucb returns contextual report" {
  let report = run_linucb(demo_contextual_env(), alpha=0.7)
  @test.assert_eq(report.policy, "linucb")
  @test.assert_eq(report.rounds, 12)
  @test.assert_eq(report.trace.length(), 12)
  @test.assert_eq(report.csv.length() > 50, true)
  @test.assert_eq(report.total_regret >= 0.0, true)
}
