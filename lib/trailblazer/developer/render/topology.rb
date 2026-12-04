module Trailblazer
  module Developer
    module Render
      module Topology
        module_function

        def call(topology, config_for_signal: {}, **options)
          colors = {
            success: "\e[32m",
            failure: "\e[33m",
            pass_fast: "\e[92m",
            fail_fast: "\e[91m",
            # FIXME: additional termini?
          }

          config_for_termini = topology.to_h[:outputs].collect do |semantic, output|
            [
              output.signal,
              {color: colors[semantic], symbol: "⏹"}
            ]
          end.to_h

          Circuit.(topology.config.circuit, config_for_signal: config_for_termini.merge(config_for_signal), **options)
        end
      end
    end
  end
end
