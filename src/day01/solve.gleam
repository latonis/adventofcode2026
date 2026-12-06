import gleam/dict
import gleam/int
import gleam/list
import gleam/option
// import gleam/order
import gleam/result

import gleam/string
import simplifile

fn read_input(t: Bool) -> String {
  let file_path = case t {
    True -> "input.test"
    False -> "input"
  }

  let assert Ok(records) = simplifile.read(from: file_path)
  records
}

pub fn main() -> Nil {
  let records = read_input(False)
  let counts =
    records
    |> string.trim
    |> string.split(on: "\n")
    |> list.fold(from: dict.new(), with: fn(acc, item) {
      dict.upsert(in: acc, update: item, with: fn(existing) {
        case existing {
          option.Some(count) -> count + 1
          option.None -> 1
        }
      })
    })
    |> dict.to_list
    |> list.sort(fn(a, b) {
      let #(_, count_a) = a
      let #(_, count_b) = b

      // part 1
      // order.negate(int.compare(count_a, count_b))

      // part 2
      int.compare(count_a, count_b)
    })
    |> list.take(3)
    |> list.fold(1, fn(acc, item) { acc * result.unwrap(int.parse(item.0), 0) })

  echo counts
  Nil
}
