require "test_helper"

class TracePresentTreeTest < Minitest::Spec
  it "renders with default settings" do
    output = Trailblazer::Developer::Trace::Present::Tree.render(
      [
        [0, :Create],
        [1, :call_task],
        [2, :a],
        [2, :b],
        [3, :call_task],
        [4, :d],
        [4, :e],
        [1, :out],
      ]
    )

    assert_equal output, %(Create
|-- call_task
|   |-- a
|   `-- b
|       `-- call_task
|           |-- d
|           `-- e
`-- out)
  end

  it "orientation: :center" do
    output = Trailblazer::Developer::Trace::Present::Tree.render(
      [
        [0, :Create],
        [1, :call_task],
        [2, :a],
        [2, :b],
        [3, :call_task],
        [4, :d],
        [4, :e],
        [1, :out],
      ],

      # orientation: :center,
      width_left: 60,
      symbols: {
        tab: "    ",
        pipe: "   │",
        branch_off: " ─┤",
        terminus: " ──┘",
      }
    )

    assert_equal output,
%(                                                      Create
                                                call_task ─┤
                                                    a ─┤   │
                                                   b ──┘   │
                                       call_task ──┘       │
                                            d ─┤           │
                                           e ──┘           │
                                                     out ──┘)
  end
end
