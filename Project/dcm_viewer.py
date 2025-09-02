import pydicom as dicom
import matplotlib.pyplot as plt
import cv2
# specify your image path
image_path = r'C:\Users\Soham Inamdar\OneDrive - Indian Institute of Technology Bombay\CS754\Project\dataset1\dicom_dir\ID_0000_AGE_0060_CONTRAST_1_CT.dcm'
ds = dicom.dcmread(image_path)
print('lyfdbkdsbc')
cv2.imshow(ds.pixel_array)