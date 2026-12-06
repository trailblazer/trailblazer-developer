module Trailblazer::Developer
  module Trace
    module Present # DISCUSS: rename to Debugger?
      module_function

      # @private
      def default_renderer(trace_node:, **)
        [trace_node.level, trace_node.id]
      end

      # Returns the console output string.
      # @private
      def render(trace:, renderer: method(:default_renderer), **options_for_renderer) # DISCUSS: {:options_for_renderer} is private, we actually don't need it.
        nodes = trace.to_a.collect do |trace_node|
          renderer.(trace_node: trace_node, trace: trace, **options_for_renderer)
        end

        Tree.render(nodes)
      end

      def build_trace_from_stack(lib_ctx, flow_options, signal, **) # FIXME: MOVE TO Trace::Node?
        stack = flow_options.fetch(:stack)

        segmenter = flow_options[:segmenter] || Trace::Node.method(:segmenter) # FIXME: move to options_for_trace?

        # Build a generic array of {Trace::Node}s.
        trace_nodes = Trace.build_nodes(stack.to_a, segmenter: segmenter)

        return lib_ctx, flow_options.merge(trace: trace_nodes), signal
      end

      def render_output(lib_ctx, flow_options, signal, **)
        # render_method = flow_options.fetch(:render_method)
        render_method = flow_options[:render_method] || method(:render) # FIXME: where to default this?  # FIXME: couldn't this be another step?

        # DISCUSS: rendering could happen in a separate, asyncable step.
        output = render_method.(**flow_options.to_h)

        return lib_ctx, flow_options.merge(output: output), signal
      end

      # "it's only gonna be 25 mins. 2 days later, *rummages for graph theory book*"
      # This is replacing hirb's Tree.
      module Tree
        module_function

        def normalize_graph_attributes(current, rows, level, index:)
          child_branches = rows.slice_when { |prev, (_id, current_level)| current_level == level + 1 }.to_a
          # pp child_branches#.to_a

          leaf_child_branch = child_branches.last

          child_branches = child_branches.flat_map do |ary|
            options_for_node = ary == leaf_child_branch ? {leaf: true} : {}

            child, *nephews = ary

            # DISCUSS: should we introduce some Node object?
            id, level, *attributes = child
            options_for_node = options_for_node.merge(parent_i: index)
            new_node = [id, level, options_for_node, *attributes]

            [
              new_node,
              *normalize_graph_attributes(
                child,
                nephews,
                level,
                index: id,
              )
            ]
          end

          return child_branches
        end

        SYMBOLS = {
          tab: "    ",
          pipe: "|   ",
          branch_off: "|-- ",
          terminus: "`-- ",
        }

        def render(nodes, symbols: SYMBOLS, width_left: nil)
          indexed_nodes = nodes.collect.with_index { |node, index| [index, *node] }

          graph_nodes = normalize_graph_attributes(nil, indexed_nodes, -1, index: nil) # one node being [id, level, {**options}, caption, *more]

          tab, pipe, branch_off, terminus = symbols[:tab], symbols[:pipe], symbols[:branch_off], symbols[:terminus]

          output = graph_nodes.collect do |id, level, options, caption|
            leaf, parent_i = options[:leaf], options[:parent_i]

            left = []
            if level > 0
              connector = leaf ? terminus : branch_off

              # find out for which "tab" we need a pipe |, if the parent is not leaf.
              left = (0..level - 2).to_a.collect do
                _, _, parent_options = graph_nodes[parent_i]

                parent_i = parent_options[:parent_i]

                parent_options[:leaf] ? tab : pipe
              end.reverse

              left << connector
            end

            line =
              if width_left
                left = left.reverse
                left = left.join("")
                _line = "#{caption}#{left}"

                _line.rjust(width_left, " ")
              else
                left = left.join("")

                "#{left}#{caption}"
              end

            line
          end.join("\n")

          return output
        end
      end
    end # Present
  end
end
