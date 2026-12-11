module Trailblazer
  module Developer
    module Render
      module Circuit
        module Introspect # DISCUSS: {Traverse}?
          module_function

          def call(circuit, level:, **) # DISCUSS: flat?
            flow_map = circuit.flow_map
            nodes    = circuit.nodes

            flow_map.flat_map do |id, connections|
              nested_rows = []

              if nodes[id].task.is_a?(Trailblazer::Circuit) # FIXME: how to detect nesting?
                nested_rows = call(nodes[id].task, level: level + 1)
              elsif nodes[id].task.is_a?(Class) && nodes[id].task < Trailblazer::Activity::DSL::Topology
              # elsif nodes[id].options[:subprocess] # FIXME: implement that.
                nested_rows = call(nodes[id].task.config.circuit, level: level + 1)
              end

              [
                [level, id, connections],
                *nested_rows
              ]
            end
          end
        end

        module_function

        def call(circuit, header: "", width_left: 45, width_right: 45, task_wrap: false, **options)
          rows = Introspect.(circuit, level: 0) # flat list [[level, ID, connections]]

          unless task_wrap
            rows = rows.find_all { |(level, _)| level == 0 } # default behavior, don't dive and traverse.
          end

          if task_wrap
            # raise "rows contain connections, and Present doesn't get it"
            captions = Trace::Present::Tree.render(rows, width_left: 0, symbols: Render::RIGHT_TO_LEFT_SYMBOLS)
              .split("\n") # FIXME.
          end


          cells = rows.collect.with_index do |(_level, id, connections), index|
            caption = id
            caption = captions[index] if task_wrap

            [
              caption,
              connections.is_a?(Trailblazer::Circuit::Resolver::Fixed) ? [nil, 0] : render_next_steps(extract_next_steps(connections), **options)
            ]
          end

          content = cells.collect { |id, (nexts, special_chars_count)|
            id    = id.to_s[0, width_left]

            nexts = nexts.to_s[0, width_right + special_chars_count]

            "│" + id.rjust(width_left, " ") + " " + nexts.ljust(width_right + special_chars_count, " ") + " │"
          }.join("\n")

          width = width_left + width_right + 4 # 4 because two | and two whitespace.

          top_margin    = "┌─" + header + "".rjust(width - 3 - header.size, "─") + "┐"
          bottom_margin = "└" + "".rjust(width - 2, "─") + "┘"

          return "#{top_margin}\n#{content}\n#{bottom_margin}"
        end

        def extract_next_steps(connections)
          connections.values.collect do |next_step_id, signal|
            [signal, next_step_id]
          end
        end

        # TODO: allow different chars for signal, for b/w output.
        def render_next_steps(connections, config_for_signal: {})
          reset = "\e[0m"
          colors = {
            Activity::Right => "\e[32m",
            Activity::Left => "\e[33m",
            Trailblazer::Circuit::Resolver::Signal::Any => "\e[95m", # violet.
            false => "\e[107m",
            true => "\e[100m",
          }

          # arrow = "→"
          # arrow = "➜"
          arrow = "▶" #

          sort_by = [Activity::Right, Activity::Railway.to_h[:outputs][:success].signal, Activity::Left]
          connections = connections.sort do |(signal, next_step_id), b| # TODO: well yeah, this is pretty basic and won't work when there's a connection other than Right as element 0.
            sort_by.index(signal) || sort_by.size # `sort': comparison of Array with Array failed (ArgumentError) when {index} is nil.
          end

          special_chars_count = 0

          string = connections.collect do |signal, next_step_id|
            if next_step_id.nil? && config = config_for_signal[signal] # FIXME: don't style termini of nested OPs
              arrow = config[:symbol]
              color = config[:color]
            elsif config = config_for_signal[signal] # FIXME: this is a terminus signal (from a nested OP) being connected to a track
              color = config[:color]
            else
              color = colors[signal] || ""
            end

            special_chars_count += color.size
            special_chars_count += reset.size

            "#{color}#{arrow} #{next_step_id}#{reset}"
          end.join(" ")

          return string, special_chars_count
        end
      end
    end
  end
end
