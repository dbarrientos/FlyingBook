module ReviewsHelper
  def star_rating(rating, size: "text-lg")
    content_tag :div, class: "flex items-center #{size}" do
      (1..5).map do |star|
        if star <= rating
          content_tag(:span, "⭐", class: "text-yellow-400")
        else
          content_tag(:span, "☆", class: "text-gray-300")
        end
      end.join.html_safe
    end
  end

  def average_rating_display(book)
    score = book.average_review_score
    
    if score.is_a?(String)
      content_tag :span, score, class: "text-gray-500 italic"
    else
      content_tag :div, class: "flex items-center space-x-2" do
        concat star_rating(score.round)
        concat content_tag(:span, "#{score}/5", class: "text-sm text-gray-600 font-medium")
      end
    end
  end
end
