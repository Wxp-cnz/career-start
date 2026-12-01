def remove_duplicates(nums):
    if not nums:
        return 0
    slow = 0
    for fast in range(1,len(nums)):
        if nums[fast] != nums[slow]:
            slow += 1
            nums[slow] = nums[fast]
    return slow + 1

cases = ([1,1,2],[0,0,0,1,1,2,5],[])
    
for case in cases:
        nums = list(case)
        k = remove_duplicates(nums)
        print(f'{case}: k={k} nums={nums[:k]}')