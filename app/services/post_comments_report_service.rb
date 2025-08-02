class PostCommentsReportService
  def initialize(user:)
    @user = user
  end

  def generate_report
    report = comments.each_with_object({}) do |comment, report|
      report[comment.lote] ||= {"overview" => { "aprovado" => 0, "rejeitado" => 0, "novo" => 0, "processando" => 0}, "total" => 0,}
      report[comment.lote]["overview"][comment.state] = comment.count
      report[comment.lote]["total"] += comment.count
    end

    report.each do |lote, states|
      report[lote]["processed"] = processed(lote, report)
      report[lote]["missing"]   = missing(lote, report)
    end

    report
  end

  private

  def processed(lote, report)
    value = report[lote]["overview"]["aprovado"].to_i + report[lote]["overview"]["rejeitado"].to_i + report[lote]["overview"]["processando"].to_i
    '%.2f%%' % ((value / report[lote]["total"].to_f) * 100)
  end

  def missing(lote, report)
    '%.2f%%' % ((report[lote]["overview"]["novo"].to_i / report[lote]["total"].to_f) * 100) 
  end

  def comments
    @comments ||= PostComment.joins(:post)
                             .where(post: {user: @user})
                             .group(:lote, :state)
                             .select('lote, state, COUNT(*) as count')
  end
end