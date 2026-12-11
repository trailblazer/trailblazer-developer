require "test_helper"

class RenderCircuitTest < Minitest::Spec
  def normalize_macro_interface; end
  def is_step?; end
  def normalize_id_for_step; end
  def build_node_for_task; end
  def build_node_for_step; end
  def build_task_wrap_pipeline; end
  def normalize_magnetic_to; end
  def normalize_prepositions; end
  def normalize_adds_insertion_args; end
  def build_task_wrap_node; end
  def build_sequence_row; end
  def compile_adds_for_sequence; end

  it "can render a table for a mostly linear circuit" do
    my_circuit = Trailblazer::Circuit::Builder.Circuit(
      [:normalize_macro_interface, method(:normalize_macro_interface)],
      [:is_step?, method(:is_step?), connections: {Trailblazer::Activity::Left => [:build_node_for_task, Trailblazer::Activity::Left], Trailblazer::Activity::Right => [:normalize_id_for_step, Trailblazer::Activity::Right]}],
      [:normalize_id_for_step, method(:normalize_id_for_step), connections: {nil => :build_node_for_step}], # DISCUSS: what if we need to know what
      [:build_node_for_task, method(:build_node_for_task), connections: {nil => :build_task_wrap_pipeline}],
      [:build_node_for_step, method(:build_node_for_step), connections: {nil => :build_task_wrap_pipeline}],
      [:build_task_wrap_pipeline, method(:build_task_wrap_pipeline)],
      [:normalize_magnetic_to, method(:normalize_magnetic_to)], # DISCUSS: position?
      [:normalize_prepositions, method(:normalize_prepositions)],
      [:normalize_adds_insertion_args, method(:normalize_adds_insertion_args)], # DISCUSS: position?
      [:build_task_wrap_node, method(:build_task_wrap_node)],
      [:build_sequence_row, method(:build_sequence_row)],
      [:compile_adds_for_sequence, method(:compile_adds_for_sequence)],
    )

    puts Trailblazer::Developer::Render::Circuit.(my_circuit, header: "my_circuit")

    assert_equal Trailblazer::Developer::Render::Circuit.(my_circuit, header: "my_circuit"),
%(┌─my_circuit─────────────────────────────────────────────────────────────────────────────────┐
│                    normalize_macro_interface                                               │
│                                     is_step? \e[32m▶ normalize_id_for_step\e[0m \e[33m▶ build_node_for_task\e[0m │
│                        normalize_id_for_step ▶ build_node_for_step\e[0m                         │
│                          build_node_for_task ▶ build_task_wrap_pipeline\e[0m                    │
│                          build_node_for_step ▶ build_task_wrap_pipeline\e[0m                    │
│                     build_task_wrap_pipeline                                               │
│                        normalize_magnetic_to                                               │
│                       normalize_prepositions                                               │
│                normalize_adds_insertion_args                                               │
│                         build_task_wrap_node                                               │
│                           build_sequence_row                                               │
│                    compile_adds_for_sequence                                               │
└────────────────────────────────────────────────────────────────────────────────────────────┘)
  end

  it "step with two outputs, one terminating" do

  end
end

class TopologyRenderTest < Minitest::Spec
  it "what" do
    my_activity = Class.new(Trailblazer::Activity::Railway) do
      step :model
      step :validate
    end

    output = Trailblazer::Developer::Render::Topology.(my_activity, header: "MyActivity")
    puts output

    assert_equal output,
%(┌─MyActivity─────────────────────────────────────────────────────────────────────────────────┐
│                                        model \e[32m▶ validate\e[0m \e[33m▶ End.failure\e[0m                      │
│                                     validate \e[32m▶ End.success\e[0m \e[33m▶ End.failure\e[0m                   │
│                                  End.success \e[32m⏹ \e[0m                                            │
│                                  End.failure \e[33m⏹ \e[0m                                            │
└────────────────────────────────────────────────────────────────────────────────────────────┘)
  end

  it "FastTrack / Operation" do
    my_operation = Class.new(Trailblazer::Operation) do
      step :model
      step :validate
    end

    output = Trailblazer::Developer::Render::Topology.(my_operation, header: "MyActivity")
    puts output

    assert_equal output, %(┌─MyActivity─────────────────────────────────────────────────────────────────────────────────┐
│                                        model \e[32m▶ validate\e[0m \e[33m▶ End.failure\e[0m                      │
│                                     validate \e[32m▶ End.success\e[0m \e[33m▶ End.failure\e[0m                   │
│                                  End.success \e[32m⏹ \e[0m                                            │
│                                  End.failure \e[33m⏹ \e[0m                                            │
│                                End.pass_fast \e[92m⏹ \e[0m                                            │
│                                End.fail_fast \e[91m⏹ \e[0m                                            │
└────────────────────────────────────────────────────────────────────────────────────────────┘)
  end

  it "FastTrack / Operation with taskWrap" do
    my_operation = Class.new(Trailblazer::Operation) do
      step :model
      step :validate
    end

    output = Trailblazer::Developer::Render::Topology.(my_operation, header: "MyActivity", task_wrap: true)
    puts output

    assert_equal output, %(┌─MyActivity─────────────────────────────────────────────────────────────────────────────────┐
│                                        model \e[32m▶ validate\e[0m \e[33m▶ End.failure\e[0m                      │
│                      task_wrap.call_task ──┘                                               │
│                       invoke_provider ─┤                                                   │
│                            is_signal? ─┤     \e[95m▶ \e[0m \e[107m▶ compute_binary_signal\e[0m                    │
│                compute_binary_signal ──┘                                                   │
│                                     validate \e[32m▶ End.success\e[0m \e[33m▶ End.failure\e[0m                   │
│                      task_wrap.call_task ──┘                                               │
│                       invoke_provider ─┤                                                   │
│                            is_signal? ─┤     \e[95m▶ \e[0m \e[107m▶ compute_binary_signal\e[0m                    │
│                compute_binary_signal ──┘                                                   │
│                                  End.success \e[32m⏹ \e[0m                                            │
│                      task_wrap.call_task ──┘                                               │
│                                  End.failure \e[33m⏹ \e[0m                                            │
│                      task_wrap.call_task ──┘                                               │
│                                End.pass_fast \e[92m⏹ \e[0m                                            │
│                      task_wrap.call_task ──┘                                               │
│                                End.fail_fast \e[91m⏹ \e[0m                                            │
│                      task_wrap.call_task ──┘                                               │
└────────────────────────────────────────────────────────────────────────────────────────────┘)
  end

  it "FastTrack / Operation with nesting, with taskWrap" do
    my_validate = Class.new(Trailblazer::Operation) do
      step :validate
    end

    my_operation = Class.new(Trailblazer::Operation) do
      step :model
      step Subprocess(my_validate), id: :Validate,
        In() => [:params]
      step :save
    end

    output = Trailblazer::Developer::Render::Topology.(my_operation, header: "MyActivity", task_wrap: true)
    puts output

    assert_equal output, %(┌─MyActivity─────────────────────────────────────────────────────────────────────────────────┐
│                                        model \e[32m▶ Validate\e[0m \e[33m▶ End.failure\e[0m                      │
│                      task_wrap.call_task ──┘                                               │
│                       invoke_provider ─┤                                                   │
│                            is_signal? ─┤     \e[95m▶ \e[0m \e[107m▶ compute_binary_signal\e[0m                    │
│                compute_binary_signal ──┘                                                   │
│                                     Validate \e[32m▶ save\e[0m \e[33m▶ End.failure\e[0m                          │
│                    variable_mapping.input ─┤                                               │
│                    in.params > params ─┤   │                                               │
│                   invoke_provider ─┤   │   │                                               │
│              wrap_value_with_hash ─┤   │   │                                               │
│           add_value_to_aggregate ──┘   │   │                                               │
│                          input.scope ──┘   │                                               │
│                       task_wrap.call_task ─┤                                               │
│                              validate ─┤   │ \e[32m▶ End.success\e[0m \e[33m▶ End.failure\e[0m                   │
│              task_wrap.call_task ──┘   │   │                                               │
│               invoke_provider ─┤       │   │                                               │
│                    is_signal? ─┤       │   │ \e[95m▶ \e[0m \e[107m▶ compute_binary_signal\e[0m                    │
│        compute_binary_signal ──┘       │   │                                               │
│                           End.success ─┤   │ \e[32m⏹ \e[0m                                            │
│              task_wrap.call_task ──┘   │   │                                               │
│                           End.failure ─┤   │ \e[33m⏹ \e[0m                                            │
│              task_wrap.call_task ──┘   │   │                                               │
│                         End.pass_fast ─┤   │ \e[92m⏹ \e[0m                                            │
│              task_wrap.call_task ──┘   │   │                                               │
│                        End.fail_fast ──┘   │ \e[91m⏹ \e[0m                                            │
│              task_wrap.call_task ──┘       │                                               │
│                  variable_mapping.output ──┘                                               │
│                 output.default_output ─┤                                                   │
│           output.merge_with_original ──┘                                                   │
│                                         save \e[32m▶ End.success\e[0m \e[33m▶ End.failure\e[0m                   │
│                      task_wrap.call_task ──┘                                               │
│                       invoke_provider ─┤                                                   │
│                            is_signal? ─┤     \e[95m▶ \e[0m \e[107m▶ compute_binary_signal\e[0m                    │
│                compute_binary_signal ──┘                                                   │
│                                  End.success \e[32m⏹ \e[0m                                            │
│                      task_wrap.call_task ──┘                                               │
│                                  End.failure \e[33m⏹ \e[0m                                            │
│                      task_wrap.call_task ──┘                                               │
│                                End.pass_fast \e[92m⏹ \e[0m                                            │
│                      task_wrap.call_task ──┘                                               │
│                                End.fail_fast \e[91m⏹ \e[0m                                            │
│                      task_wrap.call_task ──┘                                               │
└────────────────────────────────────────────────────────────────────────────────────────────┘)
  end

  it "automatically adjusts the left/right column when it's longer" do
    raise "toodo"
  end

  it "allows displaying the type of the task" do

  end

  it "allows displaying the flow_map/resolver of each task" do

  end
end

class IntrospectTest < Minitest::Spec
  it "what" do
    my_operation = Class.new(Trailblazer::Activity::Railway) do
      step :model
      # step :validate
    end

    output = Trailblazer::Developer::Render::Circuit::Introspect.(my_operation.config.circuit, level: 0)

    # each row is [level, ID, connections resolver].
    assert_equal output, [
      [0, :model, my_operation.config.circuit.flow_map[:model]],
      [1, :"task_wrap.call_task", my_operation.config.circuit.nodes[:model].task.flow_map[:"task_wrap.call_task"]],
      [2, :invoke_provider, my_operation.config.circuit.nodes[:model].task.nodes[:"task_wrap.call_task"].task.flow_map[:invoke_provider]],
      [2, :is_signal?, my_operation.config.circuit.nodes[:model].task.nodes[:"task_wrap.call_task"].task.flow_map[:is_signal?]],
      [2, :compute_binary_signal, my_operation.config.circuit.nodes[:model].task.nodes[:"task_wrap.call_task"].task.flow_map[:compute_binary_signal]],
      [0, :"End.success", my_operation.config.circuit.flow_map[:"End.success"]],
      [1, :"task_wrap.call_task", my_operation.config.circuit.nodes[:"End.success"].task.flow_map[:"task_wrap.call_task"]],
      [0, :"End.failure", my_operation.config.circuit.flow_map[:"End.failure"]],
      [1, :"task_wrap.call_task", my_operation.config.circuit.nodes[:"End.failure"].task.flow_map[:"task_wrap.call_task"]],
    ]
  end

  it "nested" do
    my_nested = Class.new(Trailblazer::Activity::Railway) do
      step :validate
    end

    my_operation = Class.new(Trailblazer::Activity::Railway) do
      step Subprocess(my_nested), id: :Validate
      # step :validate
    end

    output = Trailblazer::Developer::Render::Circuit::Introspect.(my_operation.config.circuit, level: 0)

    # each row is [level, ID, connections resolver].
    assert_equal output, [
      [0, :Validate, my_operation.config.circuit.flow_map[:Validate]],
      [1, :"task_wrap.call_task", my_operation.config.circuit.nodes[:Validate].task.flow_map[:"task_wrap.call_task"]],
      [2, :validate, my_nested.config.circuit.flow_map[:validate]],
      [3, :"task_wrap.call_task", my_nested.config.circuit.nodes[:validate].task.flow_map[:"task_wrap.call_task"]],
      [4, :invoke_provider, my_nested.config.circuit.nodes[:validate].task.nodes[:"task_wrap.call_task"].task.flow_map[:invoke_provider]],
      [4, :is_signal?, my_nested.config.circuit.nodes[:validate].task.nodes[:"task_wrap.call_task"].task.flow_map[:is_signal?]],
      [4, :compute_binary_signal, my_nested.config.circuit.nodes[:validate].task.nodes[:"task_wrap.call_task"].task.flow_map[:compute_binary_signal]],
      [2, :"End.success", my_nested.config.circuit.flow_map[:"End.success"]],
      [3, :"task_wrap.call_task", my_nested.config.circuit.nodes[:"End.success"].task.flow_map[:"task_wrap.call_task"]],
      [2, :"End.failure", my_nested.config.circuit.flow_map[:"End.failure"]],
      [3, :"task_wrap.call_task", my_nested.config.circuit.nodes[:"End.failure"].task.flow_map[:"task_wrap.call_task"]],
      [0, :"End.success", my_operation.config.circuit.flow_map[:"End.success"]],
      [1, :"task_wrap.call_task", my_operation.config.circuit.nodes[:"End.success"].task.flow_map[:"task_wrap.call_task"]],
      [0, :"End.failure", my_operation.config.circuit.flow_map[:"End.failure"]],
      [1, :"task_wrap.call_task", my_operation.config.circuit.nodes[:"End.failure"].task.flow_map[:"task_wrap.call_task"]],
    ]
  end
end
