# Backwards-compatible names for generator types that were previously exposed
# directly under Focus.
module Focus
  alias Metadata = Generator::Metadata
  alias Templates = Generator::Templates
  alias QuerySet = Generator::QuerySet
  alias Template = Generator::Template
end
