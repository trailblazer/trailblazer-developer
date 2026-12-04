require "trailblazer/circuit"
require "trailblazer/developer/version"

module Trailblazer
  module Developer
    # Your code goes here...

    # FIXME: move
    def self.puts(activity)
      puts "@@@@@ #{activity.inspect}"
      # raise activity.inspect
      if activity.is_a?(Trailblazer::Circuit)
        Kernel.puts Render::Circuit.(activity)
      elsif activity.is_a?(Class) && activity < Trailblazer::Activity::DSL::Topology
        Kernel.puts Render::Circuit.(activity.config.circuit, header: activity.to_s)
      end
    end
  end
end

require "trailblazer/developer/trace/snapshot"
require "trailblazer/developer/trace/snapshot/value"
require "trailblazer/developer/trace/snapshot/versions"
require "trailblazer/developer/trace"
require "trailblazer/developer/trace/stack"
require "trailblazer/developer/trace/present"
require "trailblazer/developer/trace/node"
require "trailblazer/developer/render"
require "trailblazer/developer/render/circuit"
require "trailblazer/developer/render/topology"
require "trailblazer/developer/wtf"
require "trailblazer/developer/wtf/renderer"
require "trailblazer/developer/wtf/application"
