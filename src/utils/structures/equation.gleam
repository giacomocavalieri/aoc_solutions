import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/result
import iv

/// An equation where variable names are of type `variable`.
pub type Equation(variable) {
  Equation(variables: Dict(variable, Float), result: #(Float, Float))
}

/// ```gleam
/// // This equation: 2b + 3c = {5, 6}
/// // Corresponds to:
/// equation.from_list(#(5, 6), [
///   #(2, "b"),
///   #(3, "c")
/// ])
/// ```
pub fn from_list(
  result: #(Float, Float),
  variables: List(#(Float, variable)),
) -> Equation(variable) {
  Equation(
    variables: list.fold(variables, dict.new(), fn(dict, pair) {
      let #(coefficient, variable) = pair
      dict.insert(dict, variable, coefficient)
    }),
    result:,
  )
}

/// Turns the system of equations into a matrix where each row has a single
/// coefficient to 1, and all the other ones are set to zero.
/// (If the system has any solution at all!)
pub fn gaussian_elimination(
  equations: iv.Array(Equation(variable)),
) -> iv.Array(Equation(variable)) {
  // This function implements the Gaussian elimination procedure in O(n^2).

  // We have to go over all the equations in the system.
  fold_equations(equations, fn(equations, i, equation_i) {
    // For each equation we will scale it so one of its non zero coefficients
    // will become `1.0`. For example:
    // ```
    // 3b + 9c = 12  // by dividing everything by 3 we get
    // 1b + 3c = 4
    // ```
    let assert Ok(#(x, c)) = non_zero_coefficient(equation_i) as "all zero row"
    let equation_i = divide(equation_i, by: c)
    let equations = iv.try_set(equations, i, equation_i)

    // After doing this we're left with a row where the variable `x` has
    // coefficient `1.0`. We subtract it from all other rows (multiplying it by
    // the appropriate factor) so that that variable is zero in all the other
    // rows.
    // At the end of this procedure we'll be left with a matrix with a solution
    // to the system (if there's one)!
    fold_equations(equations, fn(equations, j, equation_j) {
      case coefficient(equation_j, x) {
        _ if i == j -> equations
        0.0 | -0.0 -> equations
        c ->
          iv.try_set(equations, j, subtract_scaled(equation_j, c, equation_i))
      }
    })
  })
}

fn fold_equations(
  equations: iv.Array(variable),
  fun: fn(iv.Array(variable), Int, variable) -> iv.Array(variable),
) -> iv.Array(variable) {
  int.range(0, iv.size(equations), equations, fn(equations, i) {
    let assert Ok(equation_i) = iv.get(equations, i)
    fun(equations, i, equation_i)
  })
}

fn subtract_scaled(
  eq_a: Equation(variable),
  c: Float,
  eq_b: Equation(variable),
) -> Equation(variable) {
  let variables =
    dict.fold(eq_b.variables, eq_a.variables, fn(eq_a, variable, c_b) {
      case dict.get(eq_a, variable) {
        Error(_) -> dict.insert(eq_a, variable, 0.0 -. c *. c_b)
        Ok(c_a) ->
          case c_a -. c *. c_b {
            0.0 | -0.0 -> dict.delete(eq_a, variable)
            c_a -> dict.insert(eq_a, variable, c_a)
          }
      }
    })

  Equation(variables, result: #(
    eq_a.result.0 -. c *. eq_b.result.0,
    eq_a.result.1 -. c *. eq_b.result.1,
  ))
}

/// Returns the coefficient the variable has in the equation.
///
pub fn coefficient(in equation: Equation(variable), of x: variable) -> Float {
  dict.get(equation.variables, x)
  |> result.unwrap(0.0)
}

fn divide(equation: Equation(variable), by n: Float) -> Equation(variable) {
  let variables = dict.map_values(equation.variables, fn(_x, a) { a /. n })
  let result = #(equation.result.0 /. n, equation.result.1 /. n)
  Equation(variables:, result:)
}

fn non_zero_coefficient(
  equation: Equation(variable),
) -> Result(#(variable, Float), Nil) {
  dict.to_list(equation.variables)
  |> list.find_map(fn(pair) {
    case pair {
      #(_, 0.0) | #(_, -0.0) -> Error(Nil)
      pair -> Ok(pair)
    }
  })
}
