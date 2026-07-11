pub(all) struct LinearContextualEnv {
  weights : Array[Array[Double]]
  contexts : Array[Array[Double]]
} derive(Debug)

pub fn LinearContextualEnv::arm_count(self : LinearContextualEnv) -> Int {
  self.weights.length()
}

pub fn LinearContextualEnv::dimension(self : LinearContextualEnv) -> Int {
  self.weights[0].length()
}

pub fn LinearContextualEnv::round_count(self : LinearContextualEnv) -> Int {
  self.contexts.length()
}

pub fn LinearContextualEnv::context(self : LinearContextualEnv, round : Int) -> Array[Double] {
  self.contexts[round]
}

fn dot(left : Array[Double], right : Array[Double]) -> Double {
  let mut total = 0.0
  for i in 0..<left.length() {
    total = total + left[i] * right[i]
  }
  total
}

fn sigmoid(value : Double) -> Double {
  1.0 / (1.0 + @math.exp(-value))
}

fn matrix_identity(dim : Int) -> Array[Array[Double]] {
  let matrix = Array::makei(dim, fn(_) { Array::make(dim, 0.0) })
  for i in 0..<dim {
    matrix[i][i] = 1.0
  }
  matrix
}

fn matrix_vector_mul(matrix : Array[Array[Double]], vector : Array[Double]) -> Array[Double] {
  let dim = matrix.length()
  Array::makei(dim, fn(row) { dot(matrix[row], vector) })
}

fn linucb_score(
  a_inv : Array[Array[Double]],
  b : Array[Double],
  context : Array[Double],
  alpha : Double,
) -> Double {
  let theta = matrix_vector_mul(a_inv, b)
  let exploit = dot(theta, context)
  let a_inv_x = matrix_vector_mul(a_inv, context)
  let confidence = dot(context, a_inv_x)
  let safe_confidence = if confidence < 0.0 { 0.0 } else { confidence }
  exploit + alpha * @math.pow(safe_confidence, 0.5)
}

fn linucb_update(
  a_inv : Array[Array[Double]],
  b : Array[Double],
  context : Array[Double],
  reward : Double,
) -> Unit {
  let a_inv_x = matrix_vector_mul(a_inv, context)
  let denom = 1.0 + dot(context, a_inv_x)
  let dim = context.length()
  for i in 0..<dim {
    for j in 0..<dim {
      a_inv[i][j] = a_inv[i][j] - (a_inv_x[i] * a_inv_x[j]) / denom
    }
  }
  for i in 0..<dim {
    b[i] = b[i] + reward * context[i]
  }
}

pub fn LinearContextualEnv::expected_reward(
  self : LinearContextualEnv,
  arm : Int,
  context : Array[Double],
) -> Double {
  sigmoid(dot(self.weights[arm], context))
}

pub fn LinearContextualEnv::sample_reward(
  self : LinearContextualEnv,
  arm : Int,
  context : Array[Double],
  rng : @random.Rand,
) -> Double {
  let mean = self.expected_reward(arm, context)
  if rng.double() < mean { 1.0 } else { 0.0 }
}

pub fn LinearContextualEnv::best_expected_reward(
  self : LinearContextualEnv,
  context : Array[Double],
) -> Double {
  let mut best = self.expected_reward(0, context)
  for arm in 1..<self.arm_count() {
    let reward = self.expected_reward(arm, context)
    if reward > best {
      best = reward
    }
  }
  best
}

pub fn LinearContextualEnv::best_arm(
  self : LinearContextualEnv,
  context : Array[Double],
) -> Int {
  let mut best_arm = 0
  let mut best_reward = self.expected_reward(0, context)
  for arm in 1..<self.arm_count() {
    let reward = self.expected_reward(arm, context)
    if reward > best_reward {
      best_reward = reward
      best_arm = arm
    }
  }
  best_arm
}

pub fn run_linucb(env : LinearContextualEnv, alpha~ : Double) -> BanditReport {
  let arm_count = env.arm_count()
  let dim = env.dimension()
  let round_count = env.round_count()
  let rng = @random.Rand::new()
  let a_inv = Array::makei(arm_count, fn(_) { matrix_identity(dim) })
  let b = Array::makei(arm_count, fn(_) { Array::make(dim, 0.0) })
  let trace = create_empty_trace()
  let mut total_reward = 0.0
  let mut total_regret = 0.0

  for round in 0..<round_count {
    let context = env.context(round)
    let mut chosen_arm = 0
    let mut best_score = linucb_score(a_inv[0], b[0], context, alpha)
    for candidate in 1..<arm_count {
      let score = linucb_score(a_inv[candidate], b[candidate], context, alpha)
      if score > best_score {
        best_score = score
        chosen_arm = candidate
      }
    }

    let reward = env.sample_reward(chosen_arm, context, rng)
    let best_expected = env.best_expected_reward(context)
    linucb_update(a_inv[chosen_arm], b[chosen_arm], context, reward)
    total_reward = total_reward + reward
    total_regret = total_regret + (best_expected - reward)
    trace.push(RegretPoint::{
      round: round + 1,
      chosen_arm: chosen_arm,
      reward: reward,
      expected_best: best_expected,
      cumulative_reward: total_reward,
      cumulative_regret: total_regret,
    })
  }

  finish_report("linucb", arm_count, total_reward, total_regret, trace)
}

pub fn demo_contextual_env() -> LinearContextualEnv {
  LinearContextualEnv::{
    weights: [
      [0.4, -0.2, 0.7],
      [0.2, 0.5, -0.1],
      [0.7, 0.1, 0.3],
    ],
    contexts: [
      [1.0, 0.2, 0.1],
      [0.8, 0.4, 0.5],
      [0.3, 0.9, 0.4],
      [0.9, 0.1, 0.7],
      [0.2, 0.8, 0.9],
      [0.6, 0.3, 0.2],
      [0.7, 0.7, 0.1],
      [0.1, 0.5, 0.8],
      [0.5, 0.2, 0.6],
      [0.4, 0.6, 0.3],
      [0.9, 0.4, 0.2],
      [0.3, 0.7, 0.5],
    ],
  }
}
