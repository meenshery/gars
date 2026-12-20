class Ability
  include CanCan::Ability

  def initialize(user)
    can :read, Game
    can [:use, :create_user], Invite

    can :read, Post do |post|
      post.published?
    end

    return unless user.present?

    can :manage, Collection, user_id: user.id

    can [:read, :create, :update, :destroy], Post, user_id: user.id
    can [:create, :destroy], Comment, user_id: user.id
    can [:create, :update, :destroy], PostReaction, user_id: user.id
    can [:create, :update, :destroy], CommentLike, user_id: user.id
    can :create, PostReport, user_id: user.id

    return unless user.admin?

    can :access, :admin
    can [:read, :destroy], Post
    can [:read, :update], PostReport
    can :read, User

    can :destroy, User do |account|
      account.id != user.id && !account.admin?
    end

    can :read, Subscription
    can :read, AccessRequest
    can :create, Invite
  end
end