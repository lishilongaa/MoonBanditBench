pub(all) struct RegretPoint {
  round : Int
  chosen_arm : Int
  reward : Double
  expected_best : Double
  cumulative_reward : Double
  cumulative_regret : Double
} derive(Debug)

pub(all) struct BanditReport {
  policy : String
  rounds : Int
  arms : Int
  total_reward : Double
  total_regret : Double
  trace : Array[RegretPoint]
  csv : String
} derive(Debug)

pub fn RegretPoint::to_csv_row(self : RegretPoint) -> String {
  let builder = @builtin.StringBuilder()
  builder.write_string(self.round.to_string())
  builder.write_string(",")
  builder.write_string(self.chosen_arm.to_string())
  builder.write_string(",")
  builder.write_string(self.reward.to_string())
  builder.write_string(",")
  builder.write_string(self.expected_best.to_string())
  builder.write_string(",")
  builder.write_string(self.cumulative_reward.to_string())
  builder.write_string(",")
  builder.write_string(self.cumulative_regret.to_string())
  builder.to_string()
}

fn csv_escape(value : String) -> String {
  if value.contains(",") || value.contains("\"") || value.contains("\n") {
    let builder = @builtin.StringBuilder()
    builder.write_string("\"")
    for ch in value.to_iter() {
      if ch == '"' {
        builder.write_string("\"\"")
      } else {
        builder.write_char(ch)
      }
    }
    builder.write_string("\"")
    builder.to_string()
  } else {
    value
  }
}

pub fn export_regret_csv(policy : String, trace : Array[RegretPoint]) -> String {
  let builder = @builtin.StringBuilder()
  builder.write_string("policy,round,arm,reward,expected_best,cumulative_reward,cumulative_regret\n")
  for point in trace {
    builder.write_string(csv_escape(policy))
    builder.write_string(",")
    builder.write_string(point.to_csv_row())
    builder.write_string("\n")
  }
  builder.to_string()
}

pub fn summarize_report(report : BanditReport) -> String {
  let builder = @builtin.StringBuilder()
  builder.write_string(report.policy)
  builder.write_string(" | rounds=")
  builder.write_string(report.rounds.to_string())
  builder.write_string(" | arms=")
  builder.write_string(report.arms.to_string())
  builder.write_string(" | reward=")
  builder.write_string(report.total_reward.to_string())
  builder.write_string(" | regret=")
  builder.write_string(report.total_regret.to_string())
  builder.to_string()
}

pub fn BanditReport::to_markdown(self : BanditReport) -> String {
  let builder = @builtin.StringBuilder()
  builder.write_string("### ")
  builder.write_string(self.policy)
  builder.write_string("\n")
  builder.write_string("- rounds: ")
  builder.write_string(self.rounds.to_string())
  builder.write_string("\n")
  builder.write_string("- arms: ")
  builder.write_string(self.arms.to_string())
  builder.write_string("\n")
  builder.write_string("- total reward: ")
  builder.write_string(self.total_reward.to_string())
  builder.write_string("\n")
  builder.write_string("- total regret: ")
  builder.write_string(self.total_regret.to_string())
  builder.write_string("\n")
  builder.write_string("- csv rows: ")
  builder.write_string(self.trace.length().to_string())
  builder.to_string()
}

pub fn BanditReport::compact_line(self : BanditReport) -> String {
  let builder = @builtin.StringBuilder()
  builder.write_string(self.policy)
  builder.write_string(" -> reward=")
  builder.write_string(self.total_reward.to_string())
  builder.write_string(", regret=")
  builder.write_string(self.total_regret.to_string())
  builder.to_string()
}
