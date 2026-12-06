import gleam/dict
import gleam/int
import gleam/io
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

fn find_letter(letter_set: String, needle: String) -> Result(Int, Nil) {
  string.to_graphemes(letter_set)
  |> list.index_map(fn(item, idx) { #(item, idx) })
  |> list.key_find(needle)
}

fn tape_forward(
  current_letter: String,
  target_letter: String,
) -> #(Int, String) {
  let letter_set = "roygbv"

  // get index of current letter, get index of target letter, abosolute value or mod
  let cur_index = result.unwrap(find_letter(letter_set, current_letter), or: -1)
  let target_index =
    result.unwrap(find_letter(letter_set, target_letter), or: -1)

  io.println(
    "cur index is "
    <> int.to_string(cur_index)
    <> " and target index is "
    <> int.to_string(target_index),
  )

  let distance_travelled = case current_letter == target_letter {
    True -> string.length(letter_set)
    False ->
      result.unwrap(
        int.modulo(target_index - cur_index, string.length(letter_set)),
        or: -1,
      )
  }

  #(distance_travelled, target_letter)
}

// you start at r, so look for Rs first (distance is 6, not 0)
// then, longest distance will be the indexes behind it so go back from it
fn longify(input: String) -> String {
  let preferred = "rvbgyo"
  let entries =
    string.to_graphemes(input)
    |> list.fold(from: dict.new(), with: fn(acc, item) {
      dict.upsert(in: acc, update: item, with: fn(existing) {
        case existing {
          option.Some(count) -> count + 1
          option.None -> 1
        }
      })
    })

  string.to_graphemes(preferred)
  |> list.map(fn(letter) {
    let times = result.unwrap(dict.get(entries, letter), or: 0)
    string.repeat(letter, times)
  })
  |> string.concat()
}

pub fn main() -> Nil {
  let records = read_input(False) |> string.trim()
  let part_two = True

  // current letter, travelled
  let result =
    string.to_graphemes(case part_two {
      True -> records |> longify()
      False -> records
    })
    |> list.fold(from: #("r", 0), with: fn(acc, letter) {
      let #(current_letter, distance_walked) = acc
      io.println("Current letter: " <> current_letter)
      io.println(
        "I have walked " <> int.to_string(distance_walked) <> " spaces",
      )
      let #(distance, new_current) = tape_forward(current_letter, letter)

      io.println("new current letter is " <> new_current)
      io.println("")

      #(new_current, distance_walked + distance)
    })

  echo result
  // fold through the list and keep the distance travelled and
  // current letter, current letter starts with r
  Nil
}
