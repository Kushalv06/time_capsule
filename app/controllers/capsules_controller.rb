class CapsulesController < ApplicationController
  before_action :set_capsule, only: [ :show, :destroy ]

  def index
    @capsules = case params[:filter]
    when "locked"
      Capsule.locked
    when "unlocked"
      Capsule.unlocked
    else
      Capsule.all
    end
  end

  def show
  end

  def new
    @capsule = Capsule.new
  end

  def create
    @capsule = Capsule.new(capsule_params)

    if @capsule.save
      redirect_to @capsule, notice: "Capsule sealed until #{@capsule.unlock_on}."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    @capsule.destroy
    redirect_to capsules_path, notice: "Capsule deleted.", status: :see_other
  end

  private

  def set_capsule
    @capsule = Capsule.find(params[:id])
  end

  def capsule_params
    params.require(:capsule).permit(:title, :body, :unlock_on)
  end
end
