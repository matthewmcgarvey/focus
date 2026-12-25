# Windows handled by the shared SQL formatter.
module Focus::SqlFormatting
  module Windows
    def visit_window(window : Focus::Window) : Nil
      if partition_by = window.partition_by
        write "PARTITION BY "
        visit_list(partition_by)
      end
      window.order_by.try(&.accept(self))
      if frame = window.frame
        write "#{frame.mode} BETWEEN #{frame.start_bound.to_sql} AND #{frame.end_bound.to_sql} "
      end
    end
  end
end
