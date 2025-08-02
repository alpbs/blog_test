class PostComment < ApplicationRecord
  belongs_to :post
  state_machine :initial => :novo do
    before_transition :processando => :aprovado, :do => :approval_actions

    event :process do
      transition any => :processando
    end

    state :aprovado do
      validates :translated_body, presence: true
    end

    state :rejeitado
    
    event :approve do
      transition :processando => :aprovado
    end

    event :reject do
      transition :processando => :rejeitado
    end
  end

  def words_validation
    white_list = WhiteList.all.pluck(:word)
    body_word = body.split

    if white_list.intersection(body_word).size < 2
      errors.add(:body, "must contain at least 2 white list words")
    end
  end

  def body_translation
    return if translated_body.present?
    
    begin
      translator = DeepL.translate(body, 'EN', 'PT')
      self.translated_body = translator.text
    rescue Deepl::Error => e
      errors.add(:base, "Translation failed: #{e.message}")
    end
  end

  def approval_actions
    words_validation
    if errors.empty?
      body_translation
    end
  end
end
