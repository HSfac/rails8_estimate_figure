class UpdateProjectsDefaultStatus < ActiveRecord::Migration[8.0]
  def up
    # 기존 projects의 status가 nil인 것들을 pending(0)으로 설정
    execute "UPDATE projects SET status = 0 WHERE status IS NULL"
    
    # status 컬럼의 기본값을 0(pending)으로 설정
    change_column_default :projects, :status, 0
  end
  
  def down
    # 롤백 시 기본값 제거
    change_column_default :projects, :status, nil
  end
end
