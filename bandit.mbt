pub(all) struct BernoulliBandit {
  probabilities : Array[Double]
} derive(Debug)

pub fn BernoulliBandit::arm_count(self : BernoulliBandit) -> Int {
  self.probabilities.length()
}

pub fn BernoulliBandit::best_mean(self : BernoulliBandit) -> Double {
  let mut best = self.probabilities[0]
  for p in self.probabilities {
    if p > best {
      best = p
    }
  }
  best
}

pub fn BernoulliBandit::sample_reward(
  self : BernoulliBandit,
  arm : Int,
  rng : @random.Rand,
) -> Double {
  let p = self.probabilities[arm]
  if rng.double() < p { 1.0 } else { 0.0 }
}

fn BernoulliBandit::ensure_arm_count(self : BernoulliBandit) -> Unit {
  if self.arm_count() == 0 {
    abort("BernoulliBandit requires at least one arm")
  }
}

fn argmax(values : Array[Double]) -> Int {
  let mut best_index = 0
  let mut best_value = values[0]
  for i in 1..<values.length() {
    let value = values[i]
    if value > best_value {
      best_value = value
      best_index = i
    }
  }
  best_index
}

fn update_mean(previous : Double, count : Int, reward : Double) -> Double {
  previous + (reward - previous) / count.to_double()
}

fn create_empty_trace() -> Array[RegretPoint] {
  Array::new()
}

fn finish_report(
  policy : String,
  arms : Int,
  total_reward : Double,
  total_regret : Double,
  trace : Array[RegretPoint],
) -> BanditReport {
  BanditReport::{
    policy: policy,
    rounds: trace.length(),
    arms: arms,
    total_reward: total_reward,
    total_regret: total_regret,
    trace: trace,
    csv: export_regret_csv(policy, trace),
  }
}

pub fn run_epsilon_greedy(
  env : BernoulliBandit,
  rounds~ : Int,
  epsilon~ : Double,
) -> BanditReport {
  env.ensure_arm_count()
  let arm_count = env.arm_count()
  let rng = @random.Rand::new()
  let counts = Array::make(arm_count, 0)
  let means = Array::make(arm_count, 0.0)
  let trace = create_empty_trace()
  let best_mean = env.best_mean()
  let mut total_reward = 0.0
  let mut total_regret = 0.0

  for round in 0..<rounds {
    let arm =
      if round < arm_count {
        round
      } else if rng.double() < epsilon {
        rng.int(limit=arm_count)
      } else {
        argmax(means)
      }

    let reward = env.sample_reward(arm, rng)
    let next_count = counts[arm] + 1
    counts[arm] = next_count
    means[arm] = update_mean(means[arm], next_count, reward)
    total_reward = total_reward + reward
    total_regret = total_regret + (best_mean - env.probabilities[arm])
    trace.push(RegretPoint::{
      round: round + 1,
      chosen_arm: arm,
      reward: reward,
      expected_best: best_mean,
      cumulative_reward: total_reward,
      cumulative_regret: total_regret,
    })
  }

  finish_report("epsilon-greedy", arm_count, total_reward, total_regret, trace)
}

fn ucb_score(mean : Double, count : Int, round : Int, exploration : Double) -> Double {
  if count == 0 {
    1.0e18
  } else {
    let round_term = (round + 1).to_double()
    let bonus = exploration * @math.pow(@math.ln(round_term) / count.to_double(), 0.5)
    mean + bonus
  }
}

pub fn run_ucb1(
  env : BernoulliBandit,
  rounds~ : Int,
  exploration~ : Double,
) -> BanditReport {
  env.ensure_arm_count()
  let arm_count = env.arm_count()
  let rng = @random.Rand::new()
  let counts = Array::make(arm_count, 0)
  let means = Array::make(arm_count, 0.0)
  let trace = create_empty_trace()
  let best_mean = env.best_mean()
  let mut total_reward = 0.0
  let mut total_regret = 0.0

  for round in 0..<rounds {
    let arm =
      if round < arm_count {
        round
      } else {
        let mut best_arm = 0
        let mut best_score = ucb_score(means[0], counts[0], round, exploration)
        for candidate in 1..<arm_count {
          let score = ucb_score(means[candidate], counts[candidate], round, exploration)
          if score > best_score {
            best_score = score
            best_arm = candidate
          }
        }
        best_arm
      }

    let reward = env.sample_reward(arm, rng)
    let next_count = counts[arm] + 1
    counts[arm] = next_count
    means[arm] = update_mean(means[arm], next_count, reward)
    total_reward = total_reward + reward
    total_regret = total_regret + (best_mean - env.probabilities[arm])
    trace.push(RegretPoint::{
      round: round + 1,
      chosen_arm: arm,
      reward: reward,
      expected_best: best_mean,
      cumulative_reward: total_reward,
      cumulative_regret: total_regret,
    })
  }

  finish_report("ucb1", arm_count, total_reward, total_regret, trace)
}

fn sample_standard_normal(rng : @random.Rand) -> Double {
  let u1 = {
    let x = rng.double()
    if x <= 1.0e-12 { 1.0e-12 } else { x }
  }
  let u2 = rng.double()
  let radius = @math.pow(-2.0 * @math.ln(u1), 0.5)
  let angle = 2.0 * @math.PI * u2
  radius * @math.cos(angle)
}

fn sample_gamma(shape : Double, rng : @random.Rand) -> Double {
  if shape < 1.0 {
    let u = rng.double()
    sample_gamma(shape + 1.0, rng) * @math.pow(u, 1.0 / shape)
  } else {
    let d = shape - 1.0 / 3.0
    let c = 1.0 / @math.pow(9.0 * d, 0.5)
    let x = sample_standard_normal(rng)
    let v = 1.0 + c * x
    if v <= 0.0 {
      sample_gamma(shape, rng)
    } else {
      let v3 = v * v * v
      let u = {
        let raw = rng.double()
        if raw <= 1.0e-12 { 1.0e-12 } else { raw }
      }
      let x2 = x * x
      if u < 1.0 - 0.0331 * x2 * x2 {
        d * v3
      } else if @math.ln(u) < 0.5 * x2 + d * (1.0 - v3 + @math.ln(v3)) {
        d * v3
      } else {
        sample_gamma(shape, rng)
      }
    }
  }
}

fn sample_beta(alpha : Double, beta : Double, rng : @random.Rand) -> Double {
  let x = sample_gamma(alpha, rng)
  let y = sample_gamma(beta, rng)
  x / (x + y)
}

pub fn run_thompson_sampling(env : BernoulliBandit, rounds~ : Int) -> BanditReport {
  env.ensure_arm_count()
  let arm_count = env.arm_count()
  let rng = @random.Rand::new()
  let alpha = Array::make(arm_count, 1.0)
  let beta = Array::make(arm_count, 1.0)
  let trace = create_empty_trace()
  let best_mean = env.best_mean()
  let mut total_reward = 0.0
  let mut total_regret = 0.0

  for round in 0..<rounds {
    let mut chosen_arm = 0
    let mut best_sample = sample_beta(alpha[0], beta[0], rng)
    for candidate in 1..<arm_count {
      let sample = sample_beta(alpha[candidate], beta[candidate], rng)
      if sample > best_sample {
        best_sample = sample
        chosen_arm = candidate
      }
    }

    let reward = env.sample_reward(chosen_arm, rng)
    if reward >= 0.5 {
      alpha[chosen_arm] = alpha[chosen_arm] + 1.0
    } else {
      beta[chosen_arm] = beta[chosen_arm] + 1.0
    }
    total_reward = total_reward + reward
    total_regret = total_regret + (best_mean - env.probabilities[chosen_arm])
    trace.push(RegretPoint::{
      round: round + 1,
      chosen_arm: chosen_arm,
      reward: reward,
      expected_best: best_mean,
      cumulative_reward: total_reward,
      cumulative_regret: total_regret,
    })
  }

  finish_report("thompson-sampling", arm_count, total_reward, total_regret, trace)
}

pub fn demo_bernoulli_env() -> BernoulliBandit {
  BernoulliBandit::{ probabilities: [0.18, 0.37, 0.53, 0.74] }
}
