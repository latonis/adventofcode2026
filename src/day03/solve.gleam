import gleam/dict
import gleam/int
import gleam/list
import gleam/result

import gleam/string
import simplifile

pub type Point =
  #(Int, Int)

fn read_input(t: Bool) -> List(String) {
  let file_path = case t {
    True -> "input.test"
    False -> "input"
  }

  let assert Ok(records) = simplifile.read(from: file_path)
  records
  |> string.trim()
  |> string.split("\n")
}

pub fn main() -> Nil {
  let records = read_input(False)
  let height = list.length(records)
  // iter from # in each direction
  //
  // # 1 2 3 #
  // 1 1
  // 2   2
  // 3     3
  // #       #

  let grid =
    records
    |> list.index_fold(dict.new(), fn(acc, line, y) {
      line
      |> string.to_graphemes
      |> list.index_fold(acc, fn(row_acc, char, x) {
        dict.insert(row_acc, #(x, y), char)
      })
    })

  let trees =
    grid
    |> dict.filter(fn(_key, value) { value == "#" })

  echo result.unwrap(
    trees
      |> dict.to_list()
      |> list.map(fn(tree) {
        let #(#(x, y), _) = tree

        let to_check =
          int.range(from: 1, to: height, with: [], run: list.prepend)
          |> list.reverse

        to_check
        |> list.map(fn(i) {
          let square = [#(x, y), #(x + i, y), #(x, y + i), #(x + i, y + i)]
          list.map(square, fn(coord) { result.is_ok(dict.get(trees, coord)) })
        })
        |> list.filter(fn(x) { list.all(x, fn(y) { y }) })
        |> list.length
      })
      |> list.reduce(fn(acc, x) { acc + x }),
    0,
  )

  Nil
}
