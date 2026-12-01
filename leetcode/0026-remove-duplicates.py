# 26. 删除有序数组中的重复项
# 思路：快慢指针，慢指针指向已去重的末尾
# 复杂度：时间 O(n) 空间 O(1)  卡点：忘了空数组要提前返回
def remove_duplicates(nums):
    if not nums:
        return 0

    slow = 0
    for fast in range(1, len(nums)):
        if nums[fast] != nums[slow]:
            slow += 1
            nums[slow] = nums[fast]
    return slow + 1


# 验收用例
for case in ([1, 1, 2], [0, 0, 1, 1, 1, 2, 2, 3, 3, 4], [1], []):
    nums = list(case)
    k = remove_duplicates(nums)
    print(f"{case} -> k={k} nums[:k]={nums[:k]}")
