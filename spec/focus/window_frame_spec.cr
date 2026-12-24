require "../spec_helper"

describe Focus::WindowFrame do
  it "rejects negative offsets" do
    expect_raises(ArgumentError, "frame offsets must be non-negative") do
      Focus::WindowFrameBound.preceding(-1)
    end
  end

  it "rejects invalid frame bound ordering" do
    expect_raises(ArgumentError, "the start of a window frame must not be after its end") do
      Focus::WindowFrame.new(
        Focus::WindowFrame::Mode::ROWS,
        Focus::WindowFrameBound.following(1),
        Focus::WindowFrameBound.current_row
      )
    end
  end

  it "rejects unbounded endpoints in invalid positions" do
    expect_raises(ArgumentError, "UNBOUNDED FOLLOWING cannot start a window frame") do
      Focus::WindowFrame.new(
        Focus::WindowFrame::Mode::ROWS,
        Focus::WindowFrameBound.unbounded_following,
        Focus::WindowFrameBound.unbounded_following
      )
    end

    expect_raises(ArgumentError, "UNBOUNDED PRECEDING cannot end a window frame") do
      Focus::WindowFrame.new(
        Focus::WindowFrame::Mode::ROWS,
        Focus::WindowFrameBound.unbounded_preceding,
        Focus::WindowFrameBound.unbounded_preceding
      )
    end
  end
end
